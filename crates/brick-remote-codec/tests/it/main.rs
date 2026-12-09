#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use brick_remote_codec::HttpUrl;
use brick_remote_codec::key::{ALL_KEYS, Key};
use brick_remote_codec::sony::{Answer, Rpc, ircc_body, read_answer};
use brick_remote_codec::upnp::{
    DescriptionError, find_service, parse_search_answer, single_in_argument, valid_argument_name,
};

mod adb;
mod ir;
mod pronto;

const IRCC: &str = "urn:schemas-sony-com:service:IRCC:1";

fn description(service: &str) -> String {
    format!(
        "<?xml version=\"1.0\"?><root xmlns=\"urn:schemas-upnp-org:device-1-0\"><device><serviceList>{service}\
         </serviceList></device></root>"
    )
}

#[test]
fn every_key_round_trips_through_its_stable_id() {
    for key in ALL_KEYS {
        assert_eq!(Key::from_id(key.id()), Some(key));
    }
    assert_eq!(Key::from_id("Select"), None);
}

#[test]
fn relative_service_urls_resolve_against_the_description_location() {
    let location = HttpUrl::parse("http://192.168.1.20:52323/dmr.xml").unwrap();
    let entry = find_service(
        description(&format!(
            "<service><serviceType>{IRCC}</serviceType><SCPDURL>ircc.xml</SCPDURL>\
             <controlURL>/sony/ircc</controlURL></service>"
        ))
        .as_bytes(),
        &location,
        IRCC,
    )
    .unwrap();
    assert_eq!(entry.scpd_url.to_url(), "http://192.168.1.20:52323/ircc.xml");
    assert_eq!(entry.control_url.to_url(), "http://192.168.1.20:52323/sony/ircc");
}

#[test]
fn a_description_without_the_service_or_with_a_document_type_is_refused() {
    let location = HttpUrl::parse("http://tv.local/d.xml").unwrap();
    assert!(find_service(description("").as_bytes(), &location, IRCC).is_err());
    let doctype = "<?xml version=\"1.0\"?><!DOCTYPE root [<!ENTITY a \"b\">]><root/>";
    assert!(find_service(doctype.as_bytes(), &location, IRCC).is_err());
    assert!(matches!(
        find_service(&vec![b' '; 70 * 1024], &location, IRCC),
        Err(DescriptionError::TooLarge)
    ));
}

#[test]
fn the_action_argument_is_taken_only_when_exactly_one_valid_input_is_published() {
    let scpd = |arguments: &str| {
        format!(
            "<scpd><actionList><action><name>X_SendIRCC</name><argumentList>{arguments}</argumentList>\
             </action></actionList></scpd>"
        )
    };
    let input = |name: &str| format!("<argument><name>{name}</name><direction>in</direction></argument>");
    assert_eq!(
        single_in_argument(scpd(&input("Code1")).as_bytes(), "X_SendIRCC").unwrap(),
        "Code1"
    );
    assert!(single_in_argument(scpd("").as_bytes(), "X_SendIRCC").is_err());
    assert!(single_in_argument(scpd(&(input("A") + &input("B"))).as_bytes(), "X_SendIRCC").is_err());
    assert!(single_in_argument(scpd(&input("xmlCode")).as_bytes(), "X_SendIRCC").is_err());
    assert!(single_in_argument(scpd(&input("Code1")).as_bytes(), "Other").is_err());
}

#[test]
fn argument_names_follow_the_upnp_naming_rules() {
    for good in ["Code", "_x", "9a", "a.b"] {
        assert!(valid_argument_name(good), "{good}");
    }
    for bad in ["", ".a", "a b", "a<b", "XMLthing", "a/b"] {
        assert!(!valid_argument_name(bad), "{bad}");
    }
}

#[test]
fn an_infrared_body_is_refused_when_the_code_or_argument_could_break_the_envelope() {
    let body = String::from_utf8(ircc_body("Code", "AAAAAQAAAAEAAABlAw==").unwrap()).unwrap();
    assert!(body.contains("<Code>AAAAAQAAAAEAAABlAw==</Code>"));
    assert!(ircc_body("Code", "</Code><evil/>").is_none());
    assert!(ircc_body("a b", "AAAA").is_none());
}

#[test]
fn a_search_answer_needs_a_success_status_and_an_http_location() {
    let ok = b"HTTP/1.1 200 OK\r\nLOCATION: http://10.0.0.2:8080/d.xml\r\nST: x\r\nUSN: uuid:1\r\n\r\n";
    assert_eq!(parse_search_answer(ok).unwrap().location.port, 8080);
    assert!(parse_search_answer(b"HTTP/1.1 404 Not Found\r\nLOCATION: http://10.0.0.2/d.xml\r\n\r\n").is_none());
    assert!(parse_search_answer(b"HTTP/1.1 200 OK\r\nLOCATION: https://10.0.0.2/d.xml\r\n\r\n").is_none());
}

#[test]
fn an_answer_with_another_id_is_malformed() {
    let rpc = Rpc::power_status();
    assert!(String::from_utf8(rpc.body(7)).unwrap().contains("\"id\":7"));
    assert!(matches!(read_answer(br#"{"result":[{}],"id":7}"#, 7).0, Answer::Ok));
    assert!(matches!(
        read_answer(br#"{"error":[40005,"x"],"id":7}"#, 7).0,
        Answer::Error(40005)
    ));
    assert!(matches!(
        read_answer(br#"{"result":[],"id":8}"#, 7).0,
        Answer::Malformed
    ));
}
