#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HttpUrl {
    pub host: String,
    pub port: u16,
    pub path: String,
}

const MAX_URL_CHARS: usize = 2048;

impl HttpUrl {
    pub fn parse(text: &str) -> Option<Self> {
        let text = text.trim();
        if text.len() > MAX_URL_CHARS {
            return None;
        }
        let rest = strip_prefix_ignore_case(text, "http://")?;
        let (authority, path) = match rest.find(['/', '?']) {
            Some(index) => rest.split_at(index),
            None => (rest, "/"),
        };
        let (host, port) = match authority.rsplit_once(':') {
            Some((host, port)) => (host, port.parse::<u16>().ok()?),
            None => (authority, 80),
        };
        let path = if path.starts_with('/') {
            path.to_owned()
        } else {
            format!("/{path}")
        };
        valid_host(host).then(|| Self {
            host: host.to_ascii_lowercase(),
            port,
            path,
        })
    }

    pub fn resolve(&self, reference: &str) -> Option<Self> {
        let reference = reference.trim();
        if reference.len() > MAX_URL_CHARS {
            return None;
        }
        if strip_prefix_ignore_case(reference, "http://").is_some() {
            return Self::parse(reference);
        }
        if reference.contains("://") || reference.starts_with("//") {
            return None;
        }
        let path = if reference.starts_with('/') {
            reference.to_owned()
        } else {
            let base = self.path.split(['?', '#']).next().unwrap_or("/");
            let directory = base.rsplit_once('/').map_or("", |(directory, _)| directory);
            format!("{directory}/{reference}")
        };
        Some(Self {
            host: self.host.clone(),
            port: self.port,
            path,
        })
    }

    pub fn same_origin(&self, host: &str, port: u16) -> bool {
        self.host.eq_ignore_ascii_case(host) && self.port == port
    }

    pub fn to_url(&self) -> String {
        format!("http://{}:{}{}", self.host, self.port, self.path)
    }
}

fn strip_prefix_ignore_case<'a>(text: &'a str, prefix: &str) -> Option<&'a str> {
    let head = text.get(..prefix.len())?;
    head.eq_ignore_ascii_case(prefix).then(|| &text[prefix.len()..])
}

fn valid_host(host: &str) -> bool {
    !host.is_empty() && host.len() <= 253 && host.chars().all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '.')
}
