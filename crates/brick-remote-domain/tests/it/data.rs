use brick_remote_domain::api::engine::{RemoteConnection, RemoteDataImport, RemoteEngine, RemoteLayout};
use brick_remote_sim::SonyDisplayConfig;

use crate::infrared::imported;
use crate::sony::{paired, ports};
use crate::{open, path};

fn import(engine: &RemoteEngine, bytes: &[u8]) -> RemoteDataImport {
    engine.import_data(bytes.to_vec()).unwrap()
}

fn summary(engine: &RemoteEngine) -> Vec<(String, String)> {
    let mut devices: Vec<(String, String)> = engine
        .list_devices()
        .unwrap()
        .into_iter()
        .map(|device| {
            let layout = engine.show_layout(device.id.clone()).unwrap();
            (
                device.name,
                format!("{}|{:?}|{:?}", layout.base, layout.keys, layout.hidden),
            )
        })
        .collect();
    devices.sort();
    devices
}

#[test]
fn export_then_import_restores_devices_layouts_and_code_sets_without_pairing() {
    let (rig, sony) = paired(SonyDisplayConfig::default());
    let engine = &rig.engine;
    let set = imported(engine);
    let projector = engine.add_infrared_device("Projector".into(), set.id.clone()).unwrap();
    engine
        .save_layout(
            sony.clone(),
            RemoteLayout {
                base: "compact".into(),
                keys: vec!["mute".into()],
                hidden: vec!["home".into()],
            },
        )
        .unwrap();
    engine
        .save_layout(
            projector.id,
            RemoteLayout {
                base: "media".into(),
                keys: Vec::new(),
                hidden: Vec::new(),
            },
        )
        .unwrap();
    let bytes = engine.export_data().unwrap();

    let dir = tempfile::tempdir().unwrap();
    let fresh = RemoteEngine::open_with_ports(&path(&dir), &[2; 32], ports(&rig.display)).unwrap();
    assert_eq!(
        import(&fresh, &bytes),
        RemoteDataImport::Imported {
            devices_added: 2,
            devices_skipped: 0,
            code_sets_added: 1
        }
    );
    assert_eq!(summary(&fresh), summary(engine));
    let restored = fresh.list_devices().unwrap();
    let tv = restored.iter().find(|device| device.name == "Lounge").unwrap();
    assert_eq!(
        fresh.open_connection(tv.id.clone()).unwrap(),
        RemoteConnection::NeedsPairing
    );
    let ir = restored.iter().find(|device| device.name == "Projector").unwrap();
    let code_set = fresh.export_code_set(ir.ir_code_set_id.clone().unwrap()).unwrap();
    assert_eq!(code_set, engine.export_code_set(set.id).unwrap());
}

#[test]
fn an_export_never_contains_a_pairing_secret_or_hardware_address() {
    let (rig, _) = paired(SonyDisplayConfig::default());
    let text = String::from_utf8(rig.engine.export_data().unwrap()).unwrap();
    assert!(!text.contains("4321"));
    let mac = SonyDisplayConfig::default().mac.to_lowercase();
    assert!(!mac.is_empty() && !text.to_lowercase().contains(&mac));
    assert!(!text.contains("SIM-SERIAL"));
}

#[test]
fn importing_the_same_export_twice_adds_nothing_the_second_time() {
    let (rig, _) = paired(SonyDisplayConfig::default());
    imported(&rig.engine);
    let bytes = rig.engine.export_data().unwrap();
    let dir = tempfile::tempdir().unwrap();
    let fresh = open(&dir, 2).unwrap();
    import(&fresh, &bytes);
    assert_eq!(
        import(&fresh, &bytes),
        RemoteDataImport::Imported {
            devices_added: 0,
            devices_skipped: 1,
            code_sets_added: 0
        }
    );
    assert_eq!(fresh.list_devices().unwrap().len(), 1);
}

#[test]
fn a_newer_export_is_refused_naming_its_writer_and_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let newer = br#"{"format":"brick-remote-export","schema_version":2,"writer":"brick-remote 9.0.0","code_sets":[],
        "devices":[{"name":"Den","transport":"network","family":"sony-bravia","address":"192.168.1.9"}]}"#;
    assert_eq!(
        import(&engine, newer),
        RemoteDataImport::NewerVersion {
            version: 2,
            writer: "brick-remote 9.0.0".into()
        }
    );
    assert!(engine.list_devices().unwrap().is_empty());
}

#[test]
fn one_bad_field_rejects_the_whole_file() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let file = br#"{"format":"brick-remote-export","schema_version":1,"code_sets":[],"devices":[
        {"name":"Den","transport":"network","family":"sony-bravia","address":"192.168.1.9"},
        {"name":"Far","transport":"network","family":"sony-bravia","address":"8.8.8.8"}]}"#;
    assert_eq!(
        import(&engine, file),
        RemoteDataImport::Invalid {
            field: "devices[1].address".into()
        }
    );
    assert!(engine.list_devices().unwrap().is_empty());
}
