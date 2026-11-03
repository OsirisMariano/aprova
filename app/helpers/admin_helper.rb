module AdminHelper
  def admin_nav_link(name, path, icon: nil)
    active = current_page?(path)
    classes = if active
                "bg-slate-100 text-slate-900"
              else
                "text-slate-700 hover:bg-slate-50 hover:text-slate-900"
              end

    link_to path, class: "group flex items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium #{classes}" do
      safe_join([admin_nav_icon(icon), content_tag(:span, name, class: "flex-1")])
    end
  end

  def admin_pending_badge(count)
    return unless count.to_i.positive?

    content_tag(:span, count, class: "ml-auto inline-flex items-center rounded-full bg-rose-100 px-2 py-0.5 text-xs font-medium text-rose-700")
  end

  private

  def admin_nav_icon(icon)
    case icon
    when :dashboard
      content_tag(:svg, nil, class: "h-4 w-4", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "1.5", "stroke-linecap": "round", "stroke-linejoin": "round") do
        safe_join([
          content_tag(:path, nil, d: "M3 13h8V3H3v10zm0 8h8v-6H3v6zm10 0h8V11h-8v10zm0-18v6h8V3h-8z")
        ])
      end
    when :inbox
      content_tag(:svg, nil, class: "h-4 w-4", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "1.5", "stroke-linecap": "round", "stroke-linejoin": "round") do
        safe_join([
          content_tag(:path, nil, d: "M4 4h16v16H4zM4 9h16M9 4v16")
        ])
      end
    when :settings
      content_tag(:svg, nil, class: "h-4 w-4", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "1.5", "stroke-linecap": "round", "stroke-linejoin": "round") do
        safe_join([
          content_tag(:path, nil, d: "M12 15.5A3.5 3.5 0 1 0 12 8.5a3.5 3.5 0 0 0 0 7z"),
          content_tag(:path, nil, d: "M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09a1.65 1.65 0 0 0-1-1.51 1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09a1.65 1.65 0 0 0 1.51-1 1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33h.09A1.65 1.65 0 0 0 9 4.6V4a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51h.09a1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82v.09a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z")
        ])
      end
    else
      content_tag(:span, nil, class: "h-4 w-4")
    end
  end
end
