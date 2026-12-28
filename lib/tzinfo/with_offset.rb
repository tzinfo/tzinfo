# encoding: UTF-8
# frozen_string_literal: true

module TZInfo
  # The {WithOffset} module is included in {TimeWithOffset},
  # {DateTimeWithOffset} and {TimestampWithOffset}. It provides an override for
  # the {strftime} method that handles expanding the `%Z` directive according to
  # the {TimezoneOffset#abbreviation abbreviation} of the {TimezoneOffset}
  # associated with a local time.
  module WithOffset
    # Overrides the `Time`, `DateTime` or {Timestamp} version of `strftime`,
    # replacing `%Z` with the {TimezoneOffset#abbreviation abbreviation} of the
    # associated {TimezoneOffset}. Flags and a width (for example, `%^10Z`) are
    # supported. If there is no associated offset, `%Z` is expanded by the base
    # class instead.
    #
    # All the format directives handled by the base class are supported.
    #
    # @param format [String] the format string.
    # @return [String] the formatted time.
    # @raise [ArgumentError] if `format` is `nil`.
    def strftime(format)
      raise ArgumentError, 'format must be specified' unless format

      if_timezone_offset do |o|
        # Longer widths are left to the base class, which limits them.
        format = format.gsub(/%(%*)([-0_^#]*)(\d{0,4})Z/) do |directive|
          # Return %%Z unchanged so the real strftime treats it as a literal %Z
          # too.
          next directive if $1.length.odd?

          percents, flags, width = $1, $2, $3.to_i
          abbreviation = o.abbreviation

          if flags.include?('#')
            abbreviation = abbreviation.downcase
          elsif flags.include?('^')
            abbreviation = abbreviation.upcase
          end

          unless flags.include?('-')
            abbreviation = abbreviation.rjust(width, flags =~ /0[^_]*\z/ ? '0' : ' ')
          end

          "#{percents}#{abbreviation.gsub(/%/, '%%')}"
        end
      end

      super
    end

    protected

    # Performs a calculation if there is an associated {TimezoneOffset}.
    #
    # @param result [Object] a result value that can be manipulated by the block
    #   if there is an associated {TimezoneOffset}.
    # @yield [period, result] if there is an associated {TimezoneOffset}, the
    #   block is yielded to in order to calculate the method result.
    # @yieldparam period [TimezoneOffset] the associated {TimezoneOffset}.
    # @yieldparam result [Object] the `result` parameter.
    # @yieldreturn [Object] the result of the calculation performed if there is
    #   an associated {TimezoneOffset}.
    # @return [Object] the result of the block if there is an associated
    #   {TimezoneOffset}, otherwise the `result` parameter.
    #
    # @private
    def if_timezone_offset(result = nil) #:nodoc:
      to = timezone_offset
      to ? yield(to, result) : result
    end
  end
end
