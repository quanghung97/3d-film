export interface AppConfigResult {
  default_language: string;
  min_app_version: string;
  feature_flags: Record<string, boolean>;
}
