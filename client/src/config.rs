use anyhow::{bail, Context};
use serde::{Deserialize, Serialize};
use std::{env, fs, path::PathBuf, time::Duration};

#[derive(Clone, Debug)]
pub struct ClientConfig {
    pub server_address: String,
    pub tls_ca_certificate: Option<PathBuf>,
    pub connect_timeout: Duration,
    pub request_timeout: Duration,
    config_path: Option<PathBuf>,
}

#[derive(Debug, Deserialize, Serialize)]
struct StoredConfig {
    server_address: String,
    #[serde(default)]
    tls_ca_certificate: Option<PathBuf>,
}

impl ClientConfig {
    pub fn for_server(server_address: String) -> anyhow::Result<Self> {
        validate_server_address(&server_address)?;
        Ok(Self {
            server_address,
            tls_ca_certificate: None,
            connect_timeout: Duration::from_secs(5),
            request_timeout: Duration::from_secs(15),
            config_path: None,
        })
    }

    pub fn from_environment_and_args() -> anyhow::Result<Self> {
        let config_path = config_path();
        let stored_config = config_path
            .as_ref()
            .and_then(|path| fs::read_to_string(path).ok())
            .and_then(|contents| toml::from_str::<StoredConfig>(&contents).ok());
        let mut server_address = env::var("RECIPE_SERVER_ADDRESS")
            .ok()
            .or_else(|| {
                stored_config
                    .as_ref()
                    .map(|config| config.server_address.clone())
            })
            .unwrap_or_else(|| "http://127.0.0.1:50051".to_owned());
        let mut tls_ca_certificate = env::var_os("RECIPE_SERVER_CA_CERT")
            .map(PathBuf::from)
            .or_else(|| {
                stored_config
                    .as_ref()
                    .and_then(|config| config.tls_ca_certificate.clone())
            });
        let mut args = env::args().skip(1);

        while let Some(argument) = args.next() {
            match argument.as_str() {
                "--server" => {
                    server_address = args
                        .next()
                        .context("--server requires an address such as http://host:50051")?;
                }
                "--tls-ca-certificate" => {
                    tls_ca_certificate = Some(PathBuf::from(
                        args.next()
                            .context("--tls-ca-certificate requires a PEM file path")?,
                    ));
                }
                "--help" | "-h" => {
                    println!(
                        "recipe-client [--server http://host:50051] [--tls-ca-certificate ca.pem]"
                    );
                    std::process::exit(0);
                }
                unknown => bail!("unknown argument: {unknown}"),
            }
        }

        validate_server_address(&server_address)?;

        let mut config = Self::for_server(server_address)?;
        config.tls_ca_certificate = tls_ca_certificate;
        config.config_path = config_path;
        Ok(config)
    }

    pub fn update_connection(
        &mut self,
        server_address: String,
        tls_ca_certificate: String,
    ) -> anyhow::Result<()> {
        let server_address = server_address.trim().trim_end_matches('/').to_owned();
        validate_server_address(&server_address)?;
        let tls_ca_certificate = match tls_ca_certificate.trim() {
            "" => None,
            path => Some(PathBuf::from(path)),
        };
        if let Some(path) = &tls_ca_certificate {
            if !path.is_file() {
                bail!("TLS CA certificate does not exist: {}", path.display());
            }
        }

        let previous_address = std::mem::replace(&mut self.server_address, server_address);
        let previous_ca = std::mem::replace(&mut self.tls_ca_certificate, tls_ca_certificate);
        if let Err(error) = self.save() {
            self.server_address = previous_address;
            self.tls_ca_certificate = previous_ca;
            return Err(error);
        }
        Ok(())
    }

    fn save(&self) -> anyhow::Result<()> {
        let Some(path) = &self.config_path else {
            return Ok(());
        };
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }
        let contents = toml::to_string_pretty(&StoredConfig {
            server_address: self.server_address.clone(),
            tls_ca_certificate: self.tls_ca_certificate.clone(),
        })?;
        fs::write(path, contents)
            .with_context(|| format!("failed to save client settings to {}", path.display()))
    }
}

fn validate_server_address(server_address: &str) -> anyhow::Result<()> {
    if !server_address.starts_with("http://") && !server_address.starts_with("https://") {
        bail!("server address must start with http:// or https://");
    }
    tonic::transport::Endpoint::from_shared(server_address.to_owned())
        .context("server address is not a valid gRPC endpoint")?;
    Ok(())
}

fn config_path() -> Option<PathBuf> {
    if let Some(path) = env::var_os("RECIPE_CLIENT_CONFIG") {
        return Some(PathBuf::from(path));
    }
    if cfg!(target_os = "windows") {
        return env::var_os("APPDATA")
            .map(PathBuf::from)
            .map(|path| path.join("RecipeRoom").join("client.toml"));
    }
    if cfg!(target_os = "ios") {
        return env::var_os("HOME").map(PathBuf::from).map(|path| {
            path.join("Library")
                .join("Application Support")
                .join("RecipeRoom")
                .join("client.toml")
        });
    }
    env::var_os("HOME")
        .map(PathBuf::from)
        .map(|path| path.join(".config").join("recipe-room").join("client.toml"))
}

#[cfg(test)]
mod tests {
    use super::validate_server_address;

    #[test]
    fn server_address_requires_an_explicit_scheme() {
        assert!(validate_server_address("home-core:50051").is_err());
        assert!(validate_server_address("http://home-core:50051").is_ok());
    }
}
