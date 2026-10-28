# Compatibilidade entre json >= 3.0 e ActiveSupport::JSON::Encoding do Rails 8.0
module JsonQuirksModeCompatibility
  def generate(obj, opts = nil)
    opts = opts.except(:quirks_mode) if opts.is_a?(Hash) && opts.key?(:quirks_mode)
    super(obj, opts)
  end

  def parse(source, **opts)
    opts.delete(:quirks_mode)
    if opts.empty?
      super(source)
    else
      super(source, **opts)
    end
  end
end

JSON.singleton_class.prepend(JsonQuirksModeCompatibility)
