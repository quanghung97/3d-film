class AppleAttributionRequest {
  const AppleAttributionRequest(this.installationId, this.attributionToken);

  /// UUID v4 used to deduplicate this installation's Apple result.
  final String installationId;

  /// Opaque AdServices token, valid for up to 24 hours.
  final String attributionToken;

  Map<String, dynamic> toJson() => {
    'installationId': installationId,
    'attributionToken': attributionToken,
  };
}
