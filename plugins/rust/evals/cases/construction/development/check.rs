use retry_settings::{RetrySettings, RetrySettingsBuilder, RetrySettingsError};
use std::time::Duration;

fn assert_delays(settings: &RetrySettings, initial_delay: Duration, max_delay: Duration) {
    assert_eq!(settings.initial_delay(), initial_delay);
    assert_eq!(settings.max_delay(), max_delay);
}

#[test]
fn preserves_published_defaults() {
    let initial_delay = Duration::from_millis(100);
    let max_delay = Duration::from_secs(2);
    let builder = RetrySettingsBuilder::default();

    for settings in [
        RetrySettings::default(),
        RetrySettings::new(initial_delay).unwrap(),
        RetrySettings::builder().build().unwrap(),
        builder.build().unwrap(),
    ] {
        assert_delays(&settings, initial_delay, max_delay);
    }

    let settings = RetrySettings::builder()
        .initial_delay(Duration::from_millis(250))
        .build()
        .unwrap();
    assert_delays(&settings, Duration::from_millis(250), max_delay);

    let settings = RetrySettings::builder()
        .max_delay(Duration::from_millis(500))
        .build()
        .unwrap();
    assert_delays(&settings, initial_delay, Duration::from_millis(500));
}

#[test]
fn rejects_invalid_delays_on_public_paths() {
    for (initial_delay, error) in [
        (Duration::ZERO, RetrySettingsError::ZeroInitialDelay),
        (
            Duration::from_secs(3),
            RetrySettingsError::InitialDelayExceedsMax,
        ),
    ] {
        assert_eq!(RetrySettings::new(initial_delay).unwrap_err(), error);
        assert_eq!(
            RetrySettings::builder()
                .initial_delay(initial_delay)
                .build()
                .unwrap_err(),
            error
        );
    }

    for (initial_delay, max_delay, error) in [
        (
            Duration::ZERO,
            Duration::from_millis(50),
            RetrySettingsError::ZeroInitialDelay,
        ),
        (
            Duration::from_millis(100),
            Duration::ZERO,
            RetrySettingsError::InitialDelayExceedsMax,
        ),
        (
            Duration::from_millis(201),
            Duration::from_millis(200),
            RetrySettingsError::InitialDelayExceedsMax,
        ),
    ] {
        assert_eq!(
            RetrySettings::with_delays(initial_delay, max_delay).unwrap_err(),
            error
        );
        assert_eq!(
            RetrySettingsBuilder::default()
                .max_delay(max_delay)
                .initial_delay(initial_delay)
                .build()
                .unwrap_err(),
            error
        );
    }
}

#[test]
fn keeps_the_builder_reusable() {
    let delay = Duration::from_secs(3);
    let direct = RetrySettings::with_delays(delay, delay).unwrap();
    assert_delays(&direct, delay, delay);

    let default_max_delay = Duration::from_secs(2);
    let direct = RetrySettings::new(default_max_delay).unwrap();
    assert_delays(&direct, default_max_delay, default_max_delay);

    let mut builder = RetrySettings::builder();
    let first = builder
        .initial_delay(delay)
        .max_delay(delay)
        .build()
        .unwrap();
    assert_delays(&first, delay, delay);

    let shorter_max_delay = Duration::from_millis(90);
    assert_eq!(
        builder.max_delay(shorter_max_delay).build().unwrap_err(),
        RetrySettingsError::InitialDelayExceedsMax
    );
    let shorter_initial_delay = Duration::from_millis(75);
    let second = builder
        .initial_delay(shorter_initial_delay)
        .build()
        .unwrap();
    assert_delays(&second, shorter_initial_delay, shorter_max_delay);
    assert_delays(&first, delay, delay);
}
