require "rails_helper"

describe "ImageMagick security policy" do
  let(:output) { Tempfile.new(["output", ".png"]) }

  after { output.close! }

  it "denies coders that read files other than the image" do
    expect do
      MiniMagick.convert do |convert|
        convert << "text:#{Rails.root.join(".ruby-version")}"
        convert << output.path
      end
    end.to raise_error MiniMagick::Error, /security policy|not authorized/
  end

  it "keeps processing regular images" do
    MiniMagick.convert do |convert|
      convert << file_fixture("clippy.jpg").to_s
      convert.resize "10x10"
      convert << output.path
    end

    expect(File.size(output.path)).to be > 0
  end
end
