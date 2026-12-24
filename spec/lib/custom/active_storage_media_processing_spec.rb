require "rails_helper"

describe "Active Storage media processing" do
  it "does not run FFmpeg analyzers on uploaded files" do
    expect(ActiveStorage.analyzers).not_to include(ActiveStorage::Analyzer::VideoAnalyzer,
                                                   ActiveStorage::Analyzer::AudioAnalyzer)
  end

  it "does not generate video previews" do
    expect(ActiveStorage.previewers).not_to include(ActiveStorage::Previewer::VideoPreviewer)
  end
end
