use std::time::Duration;

use brick_remote_domain::api::engine::{
    RemoteCarrierRange, RemoteEngine, RemoteEnteredCode, RemoteImport, RemoteNumberCode,
};

use crate::infrared::hold_for;
use crate::open;

const EMITTER: [RemoteCarrierRange; 1] = [RemoteCarrierRange {
    min_hz: 30_000,
    max_hz: 40_000,
}];
const TWO_PART: &str = "0000 006D 0002 0001 0156 00AB 0015 0040 0156 0055";
const RC5: &str = "5000 0000 0000 0001 0003 0010";

fn parse(engine: &RemoteEngine, text: &str) -> RemoteNumberCode {
    engine.parse_number_code(text.into(), Some(EMITTER.to_vec())).unwrap()
}

fn entered(engine: &RemoteEngine) -> String {
    let codes = vec![
        RemoteEnteredCode {
            key: "power_toggle".into(),
            text: TWO_PART.into(),
        },
        RemoteEnteredCode {
            key: "volume_up".into(),
            text: RC5.into(),
        },
    ];
    match engine
        .create_code_set(
            "Fan".into(),
            "other".into(),
            String::new(),
            String::new(),
            codes,
            Some(EMITTER.to_vec()),
        )
        .unwrap()
    {
        RemoteImport::Imported { code_set } => {
            assert_eq!(code_set.source, "entered by the user");
            code_set.id
        }
        other => panic!("{other:?}"),
    }
}

#[test]
fn a_pasted_code_is_checked_and_its_sendability_shown() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    assert_eq!(
        parse(&engine, TWO_PART),
        RemoteNumberCode::Parsed {
            protocol: "pronto".into(),
            carrier_hz: 38_029,
            unsendable: None
        }
    );
    assert!(matches!(parse(&engine, RC5), RemoteNumberCode::Parsed { protocol, .. } if protocol == "rc5"));
    assert!(matches!(
        parse(&engine, "0000 0040 0001 0000 0010 0010"),
        RemoteNumberCode::Parsed { unsendable: Some(reason), .. } if reason == "remote.carrier_out_of_range"
    ));
    assert_eq!(
        parse(&engine, "0000 006D 0001 0000 0010 xx10"),
        RemoteNumberCode::Invalid { word: 5 }
    );
    assert_eq!(
        parse(&engine, "0100 006D 0001 0000 0010 0010"),
        RemoteNumberCode::Unsupported
    );
    let failure = engine.parse_number_code(TWO_PART.into(), None).unwrap_err();
    assert_eq!(failure.code, "remote.no_emitter");
}

#[test]
fn entered_codes_form_a_code_set_that_survives_export_and_import() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = entered(&engine);
    let exported = engine.export_code_set(id).unwrap();
    assert!(String::from_utf8(exported.clone()).unwrap().contains(TWO_PART));
    let other = tempfile::tempdir().unwrap();
    let fresh = open(&other, 2).unwrap();
    let RemoteImport::Imported { code_set } = fresh.import_code_set(exported.clone(), Some(EMITTER.to_vec())).unwrap()
    else {
        panic!("not imported");
    };
    assert_eq!(fresh.export_code_set(code_set.id).unwrap(), exported);
}

#[test]
fn pressing_a_number_code_sends_its_once_part_and_holding_then_repeats() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = entered(&engine);
    let press = engine
        .encode_key(id.clone(), "power_toggle".into(), EMITTER.to_vec())
        .unwrap();
    assert_eq!(press.pattern.len(), 4);
    let (frames, _) = hold_for(&engine, &id, "power_toggle", Duration::from_millis(250));
    assert!(frames.len() >= 3);
    assert_eq!(frames[0].pattern.len(), 4);
    assert!(frames[1..].iter().all(|frame| frame.pattern.len() == 2));
}

#[test]
fn a_code_set_with_a_bad_entered_code_is_not_stored() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let codes = vec![RemoteEnteredCode {
        key: "power_toggle".into(),
        text: "0000 006D 0001".into(),
    }];
    let outcome = engine
        .create_code_set(
            "Fan".into(),
            "other".into(),
            String::new(),
            String::new(),
            codes,
            Some(EMITTER.to_vec()),
        )
        .unwrap();
    assert!(matches!(outcome, RemoteImport::Invalid { .. }), "{outcome:?}");
    assert!(engine.list_devices().unwrap().is_empty());
}

#[test]
fn code_sets_saved_before_number_codes_existed_still_read_back_after_the_upgrade() {
    use brick_engine::sql::params;
    use brick_engine::{EngineBuilder, SchemaSet, StorageKey};
    use brick_remote_domain::REMOTE_SCHEMA;

    let dir = tempfile::tempdir().unwrap();
    let lock: &'static str = Box::leak(
        REMOTE_SCHEMA
            .lock
            .lines()
            .take(3)
            .collect::<Vec<_>>()
            .join("\n")
            .into_boxed_str(),
    );
    let older = SchemaSet {
        namespace: REMOTE_SCHEMA.namespace,
        migrations: &REMOTE_SCHEMA.migrations[..3],
        lock,
    };
    let key = StorageKey::from_bytes(&[1; 32]).unwrap();
    let engine = EngineBuilder::default()
        .schema(older)
        .commands(|_, store| {
            store
                .with(|store| {
                    let connection = store.connection();
                    connection
                        .execute(
                            "INSERT INTO remote_ir_code_sets (id, name, device_kind, source, licence, \
                         file_schema_version, imported_at) VALUES ('s', 'Old', 'tv', 'me', 'CC0-1.0', 1, 0);",
                            [],
                        )
                        .unwrap();
                    connection.execute(
                        "INSERT INTO remote_ir_codes (id, code_set_id, key, protocol, address, command, carrier_hz, \
                         raw_pattern) VALUES ('a', 's', 'mute', 'nec', 4, 9, 38000, NULL), \
                         ('b', 's', 'select', 'raw', NULL, NULL, 38000, ?1);",
                        params!["[900,450,560]"],
                    )
                    .unwrap();
                    Ok(())
                })
                .unwrap();
            Ok(())
        })
        .open(&dir.path().join("remote.db"), &key)
        .unwrap();
    drop(engine);
    let upgraded = open(&dir, 1).unwrap();
    let text = String::from_utf8(upgraded.export_code_set("s".into()).unwrap()).unwrap();
    assert!(text.contains("\"nec\"") && text.contains("\"raw\""), "{text}");
    assert!(text.contains("900"));
}
