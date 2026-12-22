(function() {
  "use strict";
  App.Documentable = {
    initialize: function() {
      $("#nested-documents [type=file], #nested-documents-consult-document [type=file]").each(function() {
        App.Documentable.initializeDirectUploadInput(this);
      });
      $("#nested-documents").on("cocoon:after-remove", function() {
        App.Documentable.unlockUploads();
      });
      $("#nested-documents").on("cocoon:after-insert", function(e, nested_document) {
        var input, document_fields;
        input = $(nested_document).find("[type=file]");
        document_fields = $(nested_document).closest("#nested-documents").find(".document-fields:visible");

        input.lockUpload = document_fields.length >= $("#nested-documents").data("max-documents-allowed");
        App.Documentable.initializeDirectUploadInput(input);
        if (input.lockUpload) {
          App.Documentable.lockUploads();
        }
      });

      $("#nested-documents-consult-document").on("cocoon:after-remove", function() {
        App.Documentable.unlockUploadsConsulDocument();
      });
      $("#nested-documents-consult-document").on("cocoon:after-insert", function(e, nested_document) {
        var input;
        input = $(nested_document).find("[type=file]");
        input.lockUploadConsulDocument = $(nested_document).closest("#nested-documents-consult-document").find(".document-fields:visible").length >= $("#nested-documents-consult-document").data("max-documents-allowed");
        App.Documentable.initializeDirectUploadInput(input);
        if (input.lockUploadConsulDocument) {
          App.Documentable.lockUploadsConsulDocument();
        }
      });
      App.Documentable.initializeRemoveCachedDocumentLinks();
    },
    initializeDirectUploadInput: function(input) {
      App.Attachable.setupInput({
        input: input,
        attachmentContainer: ".document-attachment",
        onSuccess: function() {
          App.Sortable.updateAllDocumentPositions();
          if (input.lockUpload) {
            App.Documentable.showNotice();
          }
          if (input.lockUploadConsulDocument) {
            App.Documentable.showNoticeConsulDocument();
          }
        },
        onError: App.Documentable.initializeDirectUploadInput
      });
    },
    lockUploads: function() {
      $("#new_document_link").addClass("hide");
    },
    lockUploadsConsulDocument: function() {
      $("#new_document_link-consult-document").addClass("hide");
    },
    unlockUploads: function() {
      $("#max-documents-notice").addClass("hide");
      $("#new_document_link").removeClass("hide");
    },
    unlockUploadsConsulDocument: function() {
      $("#max-documents-notice-consult-document").addClass("hide");
      $("#new_document_link-consult-document").removeClass("hide");
    },
    showNotice: function() {
      $("#max-documents-notice").removeClass("hide");
    },
    showNoticeConsulDocument: function() {
      $("#max-documents-notice-consult-document").removeClass("hide");
    },
    initializeRemoveCachedDocumentLinks: function() {
      $("#nested-documents").on("click", "a.remove-cached-attachment", function(event) {
        event.preventDefault();
        App.Documentable.unlockUploads();
        $(this).closest(".direct-upload").remove();
      });

      $("#nested-documents-consult-document").on("click", "a.remove-cached-attachment", function(event) {
        event.preventDefault();
        App.Documentable.unlockUploadsConsulDocument();
        $(this).closest(".direct-upload").remove();
      });
    },
    removeDocument: function(id) {
      $("#" + id).remove();
    }
  };
}).call(this);
