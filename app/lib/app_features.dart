/// The personal fork has no weather UI, fetching or weather-derived charts by default.
/// Keep the legacy data model for lossless import/backup and upstream tests.
const bool kWeatherAvailable = bool.fromEnvironment('MEGRIM_ENABLE_WEATHER');
