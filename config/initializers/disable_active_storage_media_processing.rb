# Mitigation for GHSA-v924-7rp8-4mxh. Uploading video or audio files is not supported,
# so FFmpeg does not need to run on uploaded files.
# TODO: remove after upgrading to a Rails version which includes the fix.
Rails.application.configure do
  config.active_storage.analyzers.delete(ActiveStorage::Analyzer::VideoAnalyzer)
  config.active_storage.analyzers.delete(ActiveStorage::Analyzer::AudioAnalyzer)
  config.active_storage.previewers.delete(ActiveStorage::Previewer::VideoPreviewer)
end
