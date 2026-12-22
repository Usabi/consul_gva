require "rails_helper"

describe "legislation/annotations/_comments" do
  it "renders a single votes container for each comment" do
    annotation = create(:legislation_annotation)
    comment = annotation.comments.first

    render "legislation/annotations/comments", annotation: annotation

    expect(Nokogiri::HTML(rendered).css("[id='comment_#{comment.id}_votes']").size).to eq 1
  end
end
