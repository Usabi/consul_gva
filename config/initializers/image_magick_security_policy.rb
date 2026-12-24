# Mitigation for GHSA-f3w6-w445-fwh9. The policy is copied from activestorage 8.0.5.2 and
# adds to the host policy, it does not replace it.
# TODO: remove after upgrading to a Rails version which ships this policy.
MiniMagick.configure do |config|
  config.cli_env = config.cli_env.merge(
    "MAGICK_CONFIGURE_PATH" => [Rails.root.join("config", "image_magick").to_s,
                                ENV["MAGICK_CONFIGURE_PATH"]].compact_blank.join(File::PATH_SEPARATOR)
  )
end
