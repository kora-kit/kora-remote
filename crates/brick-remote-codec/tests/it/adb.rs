use brick_remote_codec::adb::{
    AppList, HEADER_BYTES, Kind, MAX_APPS, MODULUS_BYTES, ORIGINAL_VERSION, ProtocolError, TextProblem, VERSION,
    check_payload, checksum, encode, key_command, key_record, launch_command, public_key_payload, read_app_list,
    read_header, read_identity, shell, text_commands,
};
use brick_remote_codec::key::ALL_KEYS;

fn header(message: &[u8]) -> [u8; HEADER_BYTES] {
    let mut bytes = [0; HEADER_BYTES];
    bytes.copy_from_slice(&message[..HEADER_BYTES]);
    bytes
}

#[test]
fn every_message_carries_its_inverted_command_and_the_original_version_sum() {
    for kind in Kind::ALL {
        let message = encode(kind, 7, 9, b"shell:input keyevent 3\0", ORIGINAL_VERSION);
        let read = read_header(&header(&message), 4096).unwrap();
        assert_eq!((read.kind, read.arg0, read.arg1), (kind, 7, 9));
        assert_eq!(read.checksum, checksum(&message[HEADER_BYTES..]));
        check_payload(&read, &message[HEADER_BYTES..]).unwrap();
    }
    assert_eq!(&encode(Kind::Connect, 0, 0, b"", ORIGINAL_VERSION)[..4], b"CNXN");
}

#[test]
fn the_checksum_is_the_sum_of_the_payload_bytes() {
    assert_eq!(checksum(b"123456789"), 477);
    assert_eq!(checksum(&[0xFF; 4]), 1020);
    assert_eq!(checksum(b""), 0);
}

#[test]
fn newer_versions_write_zero_in_place_of_the_sum() {
    let message = encode(Kind::Write, 1, 2, b"abc", VERSION);
    assert_eq!(read_header(&header(&message), 4096).unwrap().checksum, 0);
}

#[test]
fn a_damaged_or_oversized_message_is_a_protocol_error() {
    let mut message = encode(Kind::Write, 1, 2, b"abc", ORIGINAL_VERSION);
    let mut bad_check = header(&message);
    bad_check[20] ^= 1;
    assert_eq!(read_header(&bad_check, 4096), Err(ProtocolError::BadCheckWord));
    let mut unknown = header(&encode(Kind::Write, 1, 2, b"", VERSION));
    unknown[0..4].copy_from_slice(b"XXXX");
    unknown[20..24].copy_from_slice(&(!u32::from_le_bytes(*b"XXXX")).to_le_bytes());
    assert_eq!(read_header(&unknown, 4096), Err(ProtocolError::UnknownCommand));
    assert_eq!(
        read_header(&header(&encode(Kind::Write, 1, 2, &[0; 5000], VERSION)), 4096),
        Err(ProtocolError::TooLarge)
    );
    let read = read_header(&header(&message), 4096).unwrap();
    message[HEADER_BYTES] ^= 1;
    check_payload(&read, &message[HEADER_BYTES..]).unwrap();
    assert_eq!(check_payload(&read, b"ab"), Err(ProtocolError::TooLarge));
}

#[test]
fn the_device_identity_gives_its_kind_and_serial() {
    let identity = read_identity(b"device:G070VM1234:ro.product.name=x;\0").unwrap();
    assert_eq!(
        (identity.kind.as_str(), identity.serial.as_str()),
        ("device", "G070VM1234")
    );
    assert!(read_identity(b"device").is_none());
}

fn modulus(top: u8, bottom: u8) -> [u8; MODULUS_BYTES] {
    let mut bytes = [0; MODULUS_BYTES];
    bytes[0] = top;
    bytes[MODULUS_BYTES - 1] = bottom;
    bytes
}

fn r_squared(record: &[u8]) -> Vec<u8> {
    record[264..520].to_vec()
}

#[test]
fn the_key_record_holds_the_montgomery_values_of_the_modulus() {
    let all_ones = [0xFF; MODULUS_BYTES];
    let record = key_record(&all_ones, 65537).unwrap();
    assert_eq!(&record[0..4], &64u32.to_le_bytes());
    let n0 = u32::from_le_bytes(record[8..12].try_into().unwrap());
    let n0inv = u32::from_le_bytes(record[4..8].try_into().unwrap());
    assert_eq!(n0.wrapping_mul(n0inv), u32::MAX);
    let mut one = vec![0; 256];
    one[0] = 1;
    assert_eq!(r_squared(&record), one);
    let half_plus_one = key_record(&modulus(0x80, 1), 65537).unwrap();
    let mut four = vec![0; 256];
    four[0] = 4;
    assert_eq!(r_squared(&half_plus_one), four);
    assert_eq!(&record[520..524], &65537u32.to_le_bytes());
    assert!(key_record(&modulus(0x80, 2), 65537).is_none());
}

#[test]
fn the_public_key_is_base64_text_with_our_comment() {
    let record = key_record(&[0xFF; MODULUS_BYTES], 65537).unwrap();
    let payload = public_key_payload(&record);
    let text = std::str::from_utf8(&payload[..payload.len() - 1]).unwrap();
    let (encoded, comment) = text.split_once(' ').unwrap();
    assert_eq!(comment, "brick@remote");
    assert_eq!(encoded.len(), 524_usize.div_ceil(3) * 4);
    assert!(encoded.ends_with('='));
    assert_eq!(payload.last(), Some(&0));
}

#[test]
fn every_key_is_one_keyevent_command_with_a_number() {
    for key in ALL_KEYS {
        let command = key_command(key);
        let code = command.strip_prefix("input keyevent ").unwrap();
        assert!(code.parse::<u16>().is_ok(), "{command}");
    }
    assert_eq!(shell("input keyevent 3"), b"shell:input keyevent 3\0");
}

#[test]
fn text_is_quoted_with_spaces_escaped_and_split_into_chunks() {
    assert_eq!(text_commands("a b").unwrap(), ["input text 'a%sb'"]);
    let long = "x".repeat(450);
    let chunks = text_commands(&long).unwrap();
    assert_eq!(chunks.len(), 3);
    assert!(chunks.iter().all(|chunk| !chunk.contains('"')));
    for refused in ["it's", "100%", "line\nbreak", "café", "a\"b"] {
        let expected = if refused.contains('"') {
            Ok(())
        } else {
            Err(TextProblem::UnsupportedCharacter)
        };
        assert_eq!(text_commands(refused).map(|_| ()), expected, "{refused}");
    }
    assert_eq!(text_commands(""), Err(TextProblem::Empty));
}

#[test]
fn only_a_listed_component_shape_can_be_launched() {
    assert_eq!(
        launch_command("com.example.tv/.Main$Inner").unwrap(),
        "am start -a android.intent.action.MAIN -n com.example.tv/.Main$Inner"
    );
    for bad in ["com.example", "a/b; reboot", "a b/c", "/x", "a/"] {
        assert!(launch_command(bad).is_none(), "{bad}");
    }
}

#[test]
fn the_app_list_keeps_valid_components_once_and_spots_an_unknown_command() {
    let output = b"com.a/.Main\nnot a component\ncom.b/com.b.Start\ncom.a/.Main\n";
    assert_eq!(
        read_app_list(output),
        AppList::Apps(vec!["com.a/.Main".into(), "com.b/com.b.Start".into()])
    );
    assert_eq!(read_app_list(b""), AppList::Apps(vec![]));
    assert_eq!(
        read_app_list(b"Unknown command: query-activities"),
        AppList::Unsupported
    );
    let many: String = (0..600).map(|i| format!("p{i}/.A\n")).collect();
    assert!(matches!(read_app_list(many.as_bytes()), AppList::Apps(apps) if apps.len() == MAX_APPS));
}
