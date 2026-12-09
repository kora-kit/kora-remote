use std::time::Duration;

use brick_remote_codec::ir::{
    CarrierRange, Protocol, Unsendable, check, decode, parse_code_set, transmission, write_code_set,
};
use brick_remote_codec::pronto::{Parsed, ProntoProblem, parse};

const DIVIDER: u32 = 0x006D;

fn counts(pattern: &[u32]) -> Vec<u32> {
    pattern
        .iter()
        .map(|&micros| (f64::from(micros) / (f64::from(DIVIDER) * 0.241_246)).round() as u32)
        .collect()
}

fn pronto(once: &[u32], repeat: &[u32]) -> String {
    let mut words = vec![0, DIVIDER, once.len() as u32 / 2, repeat.len() as u32 / 2];
    words.extend(counts(once));
    words.extend(counts(repeat));
    words.iter().map(|w| format!("{w:04x}")).collect::<Vec<_>>().join(" ")
}

fn code(text: &str) -> Protocol {
    match parse(text).unwrap() {
        Parsed::Raw(code) => Protocol::Pronto(code),
        Parsed::Rc5 { address, command } => Protocol::Rc5 { address, command },
    }
}

fn nec_frames() -> (Vec<u32>, Vec<u32>) {
    let sent = transmission(&Protocol::Nec { address: 4, command: 8 }, false).unwrap();
    let mut once = sent.first.pattern;
    once.push(40_000);
    let mut repeat = sent.repeat.pattern;
    repeat.push(96_000);
    (once, repeat)
}

#[test]
fn a_number_code_written_from_an_nec_frame_sends_that_same_nec_code() {
    let (once, repeat) = nec_frames();
    let sent = transmission(&code(&pronto(&once, &repeat)), false).unwrap();
    assert!(sent.first.carrier_hz.abs_diff(38_000) < 100);
    let mut first = sent.first.clone();
    first.pattern.pop();
    first.carrier_hz = 38_000;
    assert_eq!(decode(&first), Some((Protocol::Nec { address: 4, command: 8 }, false)));
}

#[test]
fn holding_sends_the_once_part_then_the_repeat_part_back_to_back() {
    let (once, repeat) = nec_frames();
    let sent = transmission(&code(&pronto(&once, &repeat)), false).unwrap();
    assert_eq!(sent.first.pattern.len(), once.len());
    assert_eq!(sent.repeat.pattern.len(), repeat.len());
    assert_eq!(sent.after_first, Duration::from_micros(sent.first.total_us()));
    assert_eq!(sent.interval, Duration::from_micros(sent.repeat.total_us()));
}

#[test]
fn a_code_with_one_empty_part_sends_the_other_on_press() {
    let (once, repeat) = nec_frames();
    let only_repeat = transmission(&code(&pronto(&[], &repeat)), false).unwrap();
    assert_eq!(only_repeat.first, only_repeat.repeat);
    let only_once = transmission(&code(&pronto(&once, &[])), false).unwrap();
    assert_eq!(only_once.first, only_once.repeat);
    assert!(only_once.interval > Duration::from_micros(only_once.first.total_us()));
}

#[test]
fn the_short_rc5_form_is_the_same_code_as_rc5() {
    assert_eq!(
        code(" 5000 0000 0000 0001 0005 0010 "),
        Protocol::Rc5 {
            address: 5,
            command: 16
        }
    );
    assert_eq!(
        parse("5000 0000 0000 0001 0020 0010"),
        Err(ProntoProblem::Invalid { word: 4 })
    );
}

#[test]
fn a_bad_code_names_its_first_bad_word() {
    let cases = [
        ("", 0),
        ("0000 006D 0001", 3),
        ("0000 006d  0001 0000 0010 0010", 2),
        ("0000 006D 0001 0000 0010 001G", 5),
        ("0000 0000 0001 0000 0010 0010", 1),
        ("0000 006D 0000 0000", 3),
        ("0000 006D 0002 0000 0010 0010", 6),
        ("0000 006D 0001 0000 0010 0000", 5),
        ("0000 006D 0001 0000 0010 0010 0010", 6),
    ];
    for (text, word) in cases {
        assert_eq!(parse(text), Err(ProntoProblem::Invalid { word }), "{text:?}");
    }
}

#[test]
fn unmodulated_and_undescribed_kinds_are_unsupported() {
    for kind in ["0100", "5001", "6000", "6001", "7000"] {
        let text = format!("{kind} 006D 0001 0000 0010 0010");
        assert_eq!(parse(&text), Err(ProntoProblem::UnsupportedProtocol), "{kind}");
    }
}

#[test]
fn a_code_outside_the_raw_limits_is_kept_but_not_sendable() {
    let wide = code("0000 0010 0001 0000 0010 0010");
    let ranges = [CarrierRange {
        min_hz: 15_000,
        max_hz: 300_000,
    }];
    assert_eq!(check(&wide, &ranges), Err(Unsendable::CarrierOutOfRange));
    let long = code("0000 006D 0001 0000 FFFF FFFF");
    assert_eq!(check(&long, &ranges), Err(Unsendable::PatternTooLong));
}

fn file(pronto: &str) -> String {
    format!(
        r#"{{"format":"brick-remote-ircodes","schema_version":1,"name":"Fan","device_kind":"other",
        "source":"me","licence":"CC0-1.0","codes":[{{"key":"power_toggle","protocol":"pronto","pronto":"{pronto}"}}]}}"#
    )
}

#[test]
fn a_code_file_keeps_its_number_codes_through_writing_and_reading() {
    let (once, repeat) = nec_frames();
    let parsed = parse_code_set(file(&pronto(&once, &repeat)).as_bytes()).unwrap();
    assert_eq!(parse_code_set(&write_code_set(&parsed)).unwrap(), parsed);
}

#[test]
fn a_code_file_refuses_a_number_code_outside_the_raw_limits() {
    assert!(parse_code_set(file("0000 0010 0001 0000 0010 0010").as_bytes()).is_err());
    assert!(parse_code_set(file("0100 006D 0001 0000 0010 0010").as_bytes()).is_err());
}
