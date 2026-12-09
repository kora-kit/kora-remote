use brick_engine::{Command, CommandBus, CommandError};

use crate::bridge::is_bridge;
use crate::control::Extras;
use crate::rejection::Rejection;
use crate::sony::Capabilities;

pub const OTHER_FAMILY: &str = "other";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Support {
    Supported,
    NotYet,
}

impl Support {
    pub fn id(self) -> &'static str {
        match self {
            Self::Supported => "supported",
            Self::NotYet => "not_yet",
        }
    }
}

const FAMILIES: [(&str, Support); 6] = [
    ("sony-bravia", Support::Supported),
    ("lg-webos", Support::NotYet),
    ("fire-tv", Support::Supported),
    ("android-tv", Support::Supported),
    ("google-tv", Support::Supported),
    ("roku", Support::NotYet),
];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Route {
    Network,
    Infrared,
    None,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Feature {
    Keys,
    Text,
    Apps,
    Inputs,
    Wake,
}

pub const ALL_FEATURES: [Feature; 5] = [
    Feature::Keys,
    Feature::Text,
    Feature::Apps,
    Feature::Inputs,
    Feature::Wake,
];

impl Route {
    pub fn id(self) -> &'static str {
        match self {
            Self::Network => "network",
            Self::Infrared => "infrared",
            Self::None => "none",
        }
    }
}

impl Feature {
    pub fn id(self) -> &'static str {
        match self {
            Self::Keys => "keys",
            Self::Text => "text",
            Self::Apps => "apps",
            Self::Inputs => "inputs",
            Self::Wake => "wake",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Step {
    SameNetwork,
    TurnOnRemoteControl,
    UsePreSharedKey,
    TurnOnRemoteStart,
    TurnOnWakeFromNetwork,
    ImportCodeFile,
    TurnOnDebugging,
    AcceptOnDevice,
}

impl Step {
    pub fn id(self) -> &'static str {
        match self {
            Self::SameNetwork => "same_network",
            Self::TurnOnRemoteControl => "turn_on_remote_control",
            Self::UsePreSharedKey => "use_pre_shared_key",
            Self::TurnOnRemoteStart => "turn_on_remote_start",
            Self::TurnOnWakeFromNetwork => "turn_on_wake_from_network",
            Self::ImportCodeFile => "import_code_file",
            Self::TurnOnDebugging => "turn_on_debugging",
            Self::AcceptOnDevice => "accept_on_device",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Gap {
    Feature(Feature),
    HttpsOnlyModels,
    NotYetSupported,
    NoEmitter,
    OlderAndroidNeedsComputer,
}

impl Gap {
    pub fn id(self) -> &'static str {
        match self {
            Self::Feature(feature) => feature.id(),
            Self::HttpsOnlyModels => "https_only_models",
            Self::NotYetSupported => "not_yet_supported",
            Self::NoEmitter => "no_emitter",
            Self::OlderAndroidNeedsComputer => "older_android_needs_computer",
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Compatibility {
    pub family: String,
    pub route: Route,
    pub features: Vec<Feature>,
    pub steps: Vec<Step>,
    pub gaps: Vec<Gap>,
}

pub struct ListFamilies;

impl Command for ListFamilies {
    const NAME: &'static str = "remote.compat.families";
    type Output = Vec<(String, Support)>;
}

pub struct CheckCompatibility {
    pub family: String,
    pub has_emitter: bool,
}

impl Command for CheckCompatibility {
    const NAME: &'static str = "remote.compat.check";
    type Output = Compatibility;
}

pub fn register(bus: &mut CommandBus) -> Result<(), CommandError> {
    bus.register(|_: ListFamilies| {
        Ok(FAMILIES
            .iter()
            .map(|(family, support)| ((*family).to_owned(), *support))
            .collect())
    })?;
    bus.register(check)?;
    Ok(())
}

pub(crate) fn sony_features() -> Vec<Feature> {
    let capabilities = Capabilities::fullest();
    let extras = Extras::of(&capabilities);
    [
        (Feature::Keys, !capabilities.supported_keys().is_empty()),
        (Feature::Text, extras.text),
        (Feature::Apps, extras.apps),
        (Feature::Inputs, extras.inputs),
        (Feature::Wake, true),
    ]
    .into_iter()
    .filter_map(|(feature, offered)| offered.then_some(feature))
    .collect()
}

fn missing(features: &[Feature]) -> impl Iterator<Item = Gap> {
    ALL_FEATURES
        .into_iter()
        .filter(|feature| !features.contains(feature))
        .map(Gap::Feature)
}

fn check(command: CheckCompatibility) -> Result<Compatibility, CommandError> {
    let support = if command.family == OTHER_FAMILY {
        None
    } else {
        Some(
            FAMILIES
                .iter()
                .find(|(family, _)| *family == command.family)
                .map(|(_, support)| *support)
                .ok_or_else(|| Rejection::UnknownFamily.error::<CheckCompatibility>())?,
        )
    };
    let answer = |route, features: Vec<Feature>, steps, mut gaps: Vec<Gap>| {
        gaps.extend(missing(&features));
        Compatibility {
            family: command.family.clone(),
            route,
            features,
            steps,
            gaps,
        }
    };
    Ok(match (support, command.has_emitter) {
        (Some(Support::Supported), _) if is_bridge(&command.family) => answer(
            Route::Network,
            vec![Feature::Keys, Feature::Text, Feature::Apps],
            vec![Step::SameNetwork, Step::TurnOnDebugging, Step::AcceptOnDevice],
            if command.family == "fire-tv" {
                Vec::new()
            } else {
                vec![Gap::OlderAndroidNeedsComputer]
            },
        ),
        (Some(Support::Supported), _) => answer(
            Route::Network,
            sony_features(),
            vec![
                Step::SameNetwork,
                Step::TurnOnRemoteControl,
                Step::UsePreSharedKey,
                Step::TurnOnRemoteStart,
                Step::TurnOnWakeFromNetwork,
            ],
            vec![Gap::HttpsOnlyModels],
        ),
        (support, true) => answer(
            Route::Infrared,
            vec![Feature::Keys],
            vec![Step::ImportCodeFile],
            support.map(|_| Gap::NotYetSupported).into_iter().collect(),
        ),
        (support, false) => {
            let mut gaps: Vec<Gap> = support.map(|_| Gap::NotYetSupported).into_iter().collect();
            gaps.push(Gap::NoEmitter);
            answer(Route::None, Vec::new(), Vec::new(), gaps)
        }
    })
}
