# Silence Sass deprecation warnings coming from dependencies and from our own @import usage
SassC::Engine.class_eval do
  alias_method :original_initialize, :initialize

  def initialize(template, options = {})
    original_initialize(template, options.merge(quiet_deps: true, silence_deprecations: ["import"]))
  end
end
