use brick_engine::{Command, CommandError};
use brick_remote_codec::ir::{self, CarrierRange, CodeSetFile};
use brick_remote_codec::key::Key;

use crate::infrared::{CodeSetView, view};
use crate::rejection::Rejection;

pub const BUNDLED_PREFIX: &str = "bundled:";
const TEST_KEYS: [Key; 4] = [Key::PowerToggle, Key::PowerOn, Key::VolumeUp, Key::VolumeDown];

struct Bundled {
    id: &'static str,
    version: u32,
    verified: bool,
    file: &'static str,
}

const BUNDLED: [Bundled; 1] = [Bundled {
    id: "projector-set-1",
    version: 1,
    verified: false,
    file: include_str!("../bundled/projector-set-1.json"),
}];

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Candidate {
    pub bundled_id: String,
    pub version: u32,
    pub verified: bool,
    pub test_key: Key,
    pub code_set: CodeSetView,
}

pub struct ListCandidates {
    pub device_kind: String,
    pub emitter: Option<Vec<CarrierRange>>,
}

impl Command for ListCandidates {
    const NAME: &'static str = "remote.ircodeset.candidates";
    type Output = Vec<Candidate>;
}

pub(crate) fn bundled_file(code_set_id: &str) -> Option<CodeSetFile> {
    let id = code_set_id.strip_prefix(BUNDLED_PREFIX)?;
    let bundled = BUNDLED.iter().find(|bundled| bundled.id == id)?;
    ir::parse_code_set(bundled.file.as_bytes()).ok()
}

pub(crate) fn candidates(command: &ListCandidates) -> Result<Vec<Candidate>, CommandError> {
    type C = ListCandidates;
    let emitter = command
        .emitter
        .as_ref()
        .ok_or_else(|| Rejection::NoEmitter.error::<C>())?;
    let mut found: Vec<Candidate> = BUNDLED
        .iter()
        .filter_map(|bundled| {
            let id = format!("{BUNDLED_PREFIX}{}", bundled.id);
            let file = bundled_file(&id)?;
            if file.device_kind != command.device_kind {
                return None;
            }
            let code_set = view(id, &file, emitter);
            let test_key = TEST_KEYS.into_iter().find(|key| {
                code_set
                    .codes
                    .iter()
                    .any(|code| code.key == *key && code.unsendable.is_none())
            })?;
            Some(Candidate {
                bundled_id: bundled.id.to_owned(),
                version: bundled.version,
                verified: bundled.verified,
                test_key,
                code_set,
            })
        })
        .collect();
    if found.is_empty() {
        return Err(Rejection::NoBundledSets.error::<C>());
    }
    found.sort_by_key(|candidate| !candidate.verified);
    Ok(found)
}
