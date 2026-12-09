use brick_remote_codec::ir::{
    CarrierRange, FileProblem, MAX_FILE_BYTES, MAX_PATTERN_US, Protocol, Unsendable, check, decode, parse_code_set,
    transmission, write_code_set,
};
use brick_remote_codec::key::Key;

fn round_trip(protocol: &Protocol, toggle: bool) {
    let sent = transmission(protocol, toggle).unwrap();
    assert_eq!(decode(&sent.first), Some((protocol.clone(), toggle)), "{protocol:?}");
}

#[test]
fn every_nec_address_and_command_decodes_back_to_itself() {
    for address in 0..=255u8 {
        for command in 0..=255u8 {
            round_trip(&Protocol::Nec { address, command }, false);
        }
    }
}

#[test]
fn extended_nec_addresses_decode_back_to_themselves() {
    for address in (0..=u16::MAX).step_by(97).chain([0x00FF, 0x01FE, u16::MAX]) {
        if address.to_le_bytes()[0] == !address.to_le_bytes()[1] {
            continue;
        }
        for command in [0u8, 1, 0x5A, 255] {
            round_trip(&Protocol::NecExtended { address, command }, false);
        }
    }
}

#[test]
fn every_rc5_address_and_command_decodes_back_with_its_toggle() {
    for address in 0..=31u8 {
        for command in 0..=63u8 {
            round_trip(&Protocol::Rc5 { address, command }, false);
            round_trip(&Protocol::Rc5 { address, command }, true);
        }
    }
}

#[test]
fn every_encoded_pattern_starts_on_has_positive_durations_and_stays_under_two_seconds() {
    let protocols = (0..=255u8)
        .map(|value| Protocol::Nec {
            address: value,
            command: !value,
        })
        .chain((0..=31u8).map(|address| Protocol::Rc5 {
            address,
            command: 63 - address,
        }))
        .chain([Protocol::Raw {
            carrier_hz: 40_000,
            pattern: vec![100_000; 19],
        }]);
    for protocol in protocols {
        let sent = transmission(&protocol, true).unwrap();
        for frame in [&sent.first, &sent.repeat] {
            assert!(frame.pattern.len() % 2 == 1, "{protocol:?} must end on a mark");
            assert!(frame.pattern.iter().all(|&d| d > 0));
            assert!(frame.total_us() < MAX_PATTERN_US);
        }
    }
}

#[test]
fn an_nec_hold_repeats_only_the_short_repeat_form() {
    let sent = transmission(&Protocol::Nec { address: 4, command: 8 }, false).unwrap();
    assert!(decode(&sent.repeat).is_none());
    assert!(sent.repeat.total_us() < sent.first.total_us() / 4);
    assert!(sent.interval.as_micros() > u128::from(sent.first.total_us()));
}

#[test]
fn rc5_commands_without_a_published_encoding_are_not_sendable() {
    let ranges = [CarrierRange {
        min_hz: 30_000,
        max_hz: 60_000,
    }];
    assert_eq!(
        check(
            &Protocol::Rc5 {
                address: 1,
                command: 64
            },
            &ranges
        ),
        Err(Unsendable::UnsupportedProtocol)
    );
}

#[test]
fn a_code_is_sendable_only_inside_the_emitter_ranges() {
    let nec = Protocol::Nec { address: 1, command: 2 };
    let narrow = [CarrierRange {
        min_hz: 36_000,
        max_hz: 36_000,
    }];
    assert_eq!(check(&nec, &narrow), Err(Unsendable::CarrierOutOfRange));
    assert_eq!(check(&nec, &[]), Err(Unsendable::NoEmitterRanges));
    let wide = [CarrierRange {
        min_hz: 30_000,
        max_hz: 40_000,
    }];
    assert_eq!(check(&nec, &wide), Ok(()));
}

const VALID: &str = r#"{
  "format": "brick-remote-ircodes",
  "schema_version": 1,
  "name": "Bedroom projector",
  "device_kind": "projector",
  "source": "Measured from my own remote",
  "licence": "CC0-1.0",
  "codes": [
    {"key": "power_toggle", "protocol": "nec", "address": 4, "command": 8},
    {"key": "volume_up", "protocol": "rc5", "address": 0, "command": 16},
    {"key": "mute", "protocol": "nec-extended", "address": 1234, "command": 9},
    {"key": "select", "protocol": "raw", "carrier_hz": 40000, "pattern": [2400, 600, 1200]}
  ]
}"#;

#[test]
fn a_code_set_survives_writing_and_reading_back() {
    let file = parse_code_set(VALID.as_bytes()).unwrap();
    assert_eq!(file.codes.len(), 4);
    assert_eq!(file.codes[0].key, Key::PowerToggle);
    assert_eq!(parse_code_set(&write_code_set(&file)).unwrap(), file);
}

#[test]
fn one_bad_code_fails_the_whole_file_and_names_the_problem() {
    let bad = VALID.replace("\"command\": 16", "\"command\": 300");
    match parse_code_set(bad.as_bytes()) {
        Err(FileProblem::Invalid { code, field }) => assert_eq!((code, field.as_str()), (Some(1), "command")),
        other => panic!("{other:?}"),
    }
    for broken in [
        VALID.replace("power_toggle", "warp_drive"),
        VALID.replace("\"nec\"", "\"sirc\""),
        VALID.replace("\"command\": 8}", "\"command\": 8, \"extra\": 1}"),
        VALID.replace("\"volume_up\"", "\"power_toggle\""),
        VALID.replace("[2400, 600, 1200]", "[0]"),
    ] {
        assert!(matches!(
            parse_code_set(broken.as_bytes()),
            Err(FileProblem::Invalid { .. })
        ));
    }
}

#[test]
fn a_newer_or_oversized_file_is_refused() {
    let newer = VALID.replace("\"schema_version\": 1", "\"schema_version\": 4");
    assert_eq!(parse_code_set(newer.as_bytes()), Err(FileProblem::NewerVersion(4)));
    assert_eq!(
        parse_code_set(&vec![b' '; MAX_FILE_BYTES + 1]),
        Err(FileProblem::TooLarge)
    );
}
