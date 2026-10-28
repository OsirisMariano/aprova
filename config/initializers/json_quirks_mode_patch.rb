# Compatibilidade entre json >= 3.0 e ActiveSupport::JSON::Encoding do Rails 8.0
module JsonQuirksModeCompatibility
  def generate(obj, opts = nil)
    if opts.is_a?(Hash) && opts.key?(:quirks_mode)
      opts = opts.except(:quirks_mode)
    end
    super(obj, opts)
  end
end

JSON.singleton_class.prepend(JsonQuirksModeCompatibility)
