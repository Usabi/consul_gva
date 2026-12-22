// Friendly file picker: shows the selected file name and lets users clear it.
(function() {
  "use strict";

  var updatePicker = function(input) {
    var picker = $(input).closest(".comment-attachment-picker");
    var name = picker.find(".comment-attachment-name");
    var file = input.files && input.files[0];

    name.text(file ? file.name : name.data("empty"));
    picker.find(".comment-attachment-clear").toggleClass("hide", !file);
  };

  $(document).on("change", ".comment-attachment-picker input[type=file]", function() {
    updatePicker(this);
  });

  $(document).on("click", ".comment-attachment-clear", function() {
    var input = $(this).closest(".comment-attachment-picker").find("input[type=file]");

    input.val("");
    updatePicker(input[0]);
  });
}).call(this);
