pub const MAX_WORDS: usize = 516;
pub const MAX_PAIRS: u16 = 256;
const CLOCK_HZ: u64 = 4_145_146;
const PERIOD_PPM: u64 = 241_246;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum ProntoProblem {
    Invalid { word: usize },
    UnsupportedProtocol,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Parsed {
    Raw(ProntoRaw),
    Rc5 { address: u8, command: u8 },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ProntoRaw {
    words: Vec<u16>,
}

impl ProntoRaw {
    pub fn text(&self) -> String {
        self.words
            .iter()
            .map(|word| format!("{word:04X}"))
            .collect::<Vec<_>>()
            .join(" ")
    }

    pub fn carrier_hz(&self) -> u32 {
        let divider = u64::from(self.words[1]);
        u32::try_from((CLOCK_HZ + divider / 2) / divider).unwrap_or(u32::MAX)
    }

    fn durations(&self, from: usize, pairs: usize) -> Vec<u32> {
        let divider = u64::from(self.words[1]);
        self.words[from..from + pairs * 2]
            .iter()
            .map(|&count| {
                let micros = (u64::from(count) * divider * PERIOD_PPM + 500_000) / 1_000_000;
                u32::try_from(micros).unwrap_or(u32::MAX)
            })
            .collect()
    }

    pub fn once(&self) -> Vec<u32> {
        self.durations(4, usize::from(self.words[2]))
    }

    pub fn repeat(&self) -> Vec<u32> {
        self.durations(4 + usize::from(self.words[2]) * 2, usize::from(self.words[3]))
    }
}

fn words(text: &str) -> Result<Vec<u16>, ProntoProblem> {
    let text = text.trim_matches(' ');
    if text.is_empty() {
        return Err(ProntoProblem::Invalid { word: 0 });
    }
    let mut words = Vec::new();
    for (index, word) in text.split(' ').enumerate() {
        if index >= MAX_WORDS || word.len() != 4 || !word.bytes().all(|b| b.is_ascii_hexdigit()) {
            return Err(ProntoProblem::Invalid { word: index });
        }
        words.push(u16::from_str_radix(word, 16).map_err(|_| ProntoProblem::Invalid { word: index })?);
    }
    Ok(words)
}

pub fn parse(text: &str) -> Result<Parsed, ProntoProblem> {
    let words = words(text)?;
    if words.len() < 4 {
        return Err(ProntoProblem::Invalid { word: words.len() });
    }
    match words[0] {
        0x0000 => raw(words),
        0x5000 => rc5(&words),
        _ => Err(ProntoProblem::UnsupportedProtocol),
    }
}

fn raw(words: Vec<u16>) -> Result<Parsed, ProntoProblem> {
    if words[1] == 0 {
        return Err(ProntoProblem::Invalid { word: 1 });
    }
    let (once, repeat) = (words[2], words[3]);
    if once > MAX_PAIRS {
        return Err(ProntoProblem::Invalid { word: 2 });
    }
    if repeat > MAX_PAIRS || (once == 0 && repeat == 0) {
        return Err(ProntoProblem::Invalid { word: 3 });
    }
    let expected = 4 + 2 * (usize::from(once) + usize::from(repeat));
    if words.len() != expected {
        return Err(ProntoProblem::Invalid {
            word: words.len().min(expected),
        });
    }
    if let Some(zero) = words[4..].iter().position(|&count| count == 0) {
        return Err(ProntoProblem::Invalid { word: zero + 4 });
    }
    Ok(Parsed::Raw(ProntoRaw { words }))
}

fn rc5(words: &[u16]) -> Result<Parsed, ProntoProblem> {
    for (index, expected) in [(1, 0x0000), (2, 0x0000), (3, 0x0001)] {
        if words[index] != expected {
            return Err(ProntoProblem::Invalid { word: index });
        }
    }
    if words.len() != 6 {
        return Err(ProntoProblem::Invalid {
            word: words.len().min(6),
        });
    }
    let address = u8::try_from(words[4])
        .ok()
        .filter(|a| *a <= 31)
        .ok_or(ProntoProblem::Invalid { word: 4 })?;
    let command = u8::try_from(words[5])
        .ok()
        .filter(|c| *c <= 127)
        .ok_or(ProntoProblem::Invalid { word: 5 })?;
    Ok(Parsed::Rc5 { address, command })
}
