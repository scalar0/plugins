use std::time::Duration;

const DEFAULT_INITIAL_DELAY: Duration = Duration::from_millis(100);
const DEFAULT_MAX_DELAY: Duration = Duration::from_secs(2);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RetrySettingsError {
    ZeroInitialDelay,
    InitialDelayExceedsMax,
}

/// The delays that the retry worker uses.
#[derive(Debug, PartialEq, Eq)]
pub struct RetrySettings {
    initial_delay: Duration,
}

impl RetrySettings {
    pub fn new(initial_delay: Duration) -> Result<Self, RetrySettingsError> {
        if initial_delay.is_zero() {
            return Err(RetrySettingsError::ZeroInitialDelay);
        }
        if initial_delay > DEFAULT_MAX_DELAY {
            return Err(RetrySettingsError::InitialDelayExceedsMax);
        }
        Ok(Self { initial_delay })
    }

    pub fn initial_delay(&self) -> Duration {
        self.initial_delay
    }

    pub fn max_delay(&self) -> Duration {
        DEFAULT_MAX_DELAY
    }

    pub fn builder() -> RetrySettingsBuilder {
        RetrySettingsBuilder::default()
    }
}

impl Default for RetrySettings {
    fn default() -> Self {
        Self {
            initial_delay: DEFAULT_INITIAL_DELAY,
        }
    }
}

pub struct RetrySettingsBuilder {
    initial_delay: Duration,
}

impl Default for RetrySettingsBuilder {
    fn default() -> Self {
        Self {
            initial_delay: DEFAULT_INITIAL_DELAY,
        }
    }
}

impl RetrySettingsBuilder {
    pub fn initial_delay(&mut self, delay: Duration) -> &mut Self {
        self.initial_delay = delay;
        self
    }

    pub fn build(&self) -> Result<RetrySettings, RetrySettingsError> {
        RetrySettings::new(self.initial_delay)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn new_rejects_zero_initial_delay() {
        assert_eq!(
            RetrySettings::new(Duration::ZERO),
            Err(RetrySettingsError::ZeroInitialDelay)
        );
    }
}
