module ChartsHelper
  CHART_WIDTH = 1000
  CHART_HEIGHT = 240
  CHART_TOP = 16
  CHART_BOTTOM = 8
  CHART_Y_DIVISIONS = 4

  # Monta toda a geometria do gráfico (pontos, curva, área, grade e rótulos)
  # a partir da série devolvida por Admin::DashboardController.accesses_series.
  def chart_geometry(series, width: CHART_WIDTH, height: CHART_HEIGHT)
    plot_top = CHART_TOP
    plot_bottom = height - CHART_BOTTOM
    plot_height = plot_bottom - plot_top
    scale = chart_scale(series.map { |point| point[:value].to_i }.max.to_i)
    denominator = scale[:max].zero? ? 1 : scale[:max]
    count = series.size

    points = series.each_with_index.map do |point, index|
      x = count > 1 ? index * (width.to_f / (count - 1)) : width / 2.0
      y = plot_bottom - (point[:value].to_i.to_f / denominator * plot_height)

      {
        x: x,
        y: y.clamp(plot_top, plot_bottom),
        value: point[:value].to_i,
        tooltip: point[:tooltip]
      }
    end

    {
      width: width,
      height: height,
      points: points,
      line_path: chart_smooth_path(points, y_min: plot_top, y_max: plot_bottom),
      area_path: chart_area_path(points, plot_bottom, y_min: plot_top, y_max: plot_bottom),
      gridlines: scale[:ticks].map do |tick|
        { y: plot_bottom - (tick.to_f / denominator * plot_height), label: chart_number(tick) }
      end,
      x_labels: chart_x_labels(series),
      empty: series.sum { |point| point[:value].to_i }.zero?,
      total: series.sum { |point| point[:value].to_i }
    }
  end

  # Escala "arredondada" (nice numbers) para o eixo Y.
  # Ex.: máximo 17 com 4 divisões -> passo 5, topo 20 (0, 5, 10, 15, 20).
  def chart_scale(max_value, divisions: CHART_Y_DIVISIONS)
    max_value = max_value.to_i
    return chart_scale_result(1, divisions) if max_value <= 0

    raw_step = max_value.to_f / divisions
    magnitude = 10**Math.log10(raw_step).floor
    normalized = raw_step / magnitude

    nice = if normalized <= 1
             1
    elsif normalized <= 2
             2
    elsif normalized <= 2.5
             2.5
    elsif normalized <= 5
             5
    else
             10
    end

    chart_scale_result([ (nice * magnitude).ceil, 1 ].max, divisions)
  end

  # Curva suave passando por todos os pontos (Catmull-Rom convertido em Bézier).
  # Os pontos de controle são limitados à área de plotagem para a curva não
  # "vazar" acima do topo nem abaixo da base.
  def chart_smooth_path(points, y_min: 0, y_max: CHART_HEIGHT)
    return "" if points.empty?

    path = +"M #{chart_coord(points.first[:x])},#{chart_coord(points.first[:y])}"
    return path if points.size == 1

    points.each_with_index do |point, index|
      next if index == points.size - 1

      previous_point = index.zero? ? point : points[index - 1]
      next_point = points[index + 1]
      following_point = points[index + 2] || next_point

      control_1_x = point[:x] + (next_point[:x] - previous_point[:x]) / 6.0
      control_1_y = (point[:y] + (next_point[:y] - previous_point[:y]) / 6.0).clamp(y_min, y_max)
      control_2_x = next_point[:x] - (following_point[:x] - point[:x]) / 6.0
      control_2_y = (next_point[:y] - (following_point[:y] - point[:y]) / 6.0).clamp(y_min, y_max)

      path << " C #{chart_coord(control_1_x)},#{chart_coord(control_1_y)}"
      path << " #{chart_coord(control_2_x)},#{chart_coord(control_2_y)}"
      path << " #{chart_coord(next_point[:x])},#{chart_coord(next_point[:y])}"
    end

    path
  end

  # Fecha a linha na base para preencher a área com o gradiente.
  def chart_area_path(points, baseline, y_min: 0, y_max: CHART_HEIGHT)
    return "" if points.size < 2

    line = chart_smooth_path(points, y_min: y_min, y_max: y_max)
    "#{line} L #{chart_coord(points.last[:x])},#{chart_coord(baseline)}" \
      " L #{chart_coord(points.first[:x])},#{chart_coord(baseline)} Z"
  end

  # Índices de rótulos no eixo X, sempre incluindo o primeiro e o último.
  # 5 rótulos cabem sem sobreposição até em telas de 390px.
  def chart_x_label_indices(size, max_labels: 5)
    return [] if size.zero?
    return (0...size).to_a if size <= max_labels

    step = (size - 1).to_f / (max_labels - 1)
    (0...max_labels).map { |index| (index * step).round }.uniq
  end

  def chart_x_labels(series, max_labels: 5)
    size = series.size

    chart_x_label_indices(size, max_labels: max_labels).each_with_index.map do |index, position|
      left = size > 1 ? index.to_f / (size - 1) * 100 : 50.0
      { label: series[index][:label], left: left.round(3), hide_on_mobile: position.odd? }
    end
  end

  def chart_number(value)
    value = value.to_i
    return value.to_s if value.abs < 1000

    decimals = (value % 1000).zero? ? 0 : 1
    "#{number_with_precision(value / 1000.0, precision: decimals, delimiter: '.', separator: ',')}k"
  end

  def chart_coord(value)
    formatted = format("%.2f", value.to_f)
    return formatted unless formatted.include?(".")

    formatted.sub(/0+\z/, "").sub(/\.\z/, "")
  end

  private

  def chart_scale_result(step, divisions)
    { max: step * divisions, step: step, ticks: (0..divisions).map { |index| index * step } }
  end
end
