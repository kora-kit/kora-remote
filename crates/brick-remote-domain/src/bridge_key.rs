use brick_remote_codec::adb::{self, KEY_RECORD_BYTES, MODULUS_BYTES, TOKEN_BYTES};
use rsa::pkcs8::{DecodePrivateKey, EncodePrivateKey};
use rsa::traits::PublicKeyParts;
use rsa::{Pkcs1v15Sign, PrivateKey};

pub(crate) struct BridgeKey {
    key: PrivateKey,
}

impl BridgeKey {
    pub(crate) fn generate() -> Option<Self> {
        let mut rng = getrandom::SysRng;
        let key = PrivateKey::new(&mut rng, MODULUS_BYTES * 8).ok()?;
        (key.n_bytes().len() == MODULUS_BYTES).then_some(Self { key })
    }

    pub(crate) fn from_der(der: &[u8]) -> Option<Self> {
        PrivateKey::from_pkcs8_der(der).ok().map(|key| Self { key })
    }

    pub(crate) fn to_der(&self) -> Option<Vec<u8>> {
        self.key
            .to_pkcs8_der()
            .ok()
            .map(|document| document.as_bytes().to_vec())
    }

    pub(crate) fn sign(&self, token: &[u8]) -> Option<Vec<u8>> {
        if token.len() != TOKEN_BYTES {
            return None;
        }
        self.key.sign(Pkcs1v15Sign::new::<sha1::Sha1>(), token).ok()
    }

    pub(crate) fn record(&self) -> Option<[u8; KEY_RECORD_BYTES]> {
        let modulus: [u8; MODULUS_BYTES] = self.key.n_bytes().as_ref().try_into().ok()?;
        let exponent = self.key.e_bytes().iter().try_fold(0u32, |acc, &byte| {
            acc.checked_mul(256).map(|value| value | u32::from(byte))
        })?;
        adb::key_record(&modulus, exponent)
    }

    pub(crate) fn public_payload(&self) -> Option<Vec<u8>> {
        self.record().map(|record| adb::public_key_payload(&record))
    }
}
