require "test_helper"

class ChartsHelperTest < ActionView::TestCase
  include ChartsHelper

  test "escala arredonda o topo para números redondos" do
    assert_equal 20, chart_scale(17)[:max]
    assert_equal [ 0, 5, 10, 15, 20 ], chart_scale(17)[:ticks]

    assert_equal 800, chart_scale(703)[:max]
    assert_equal [ 0, 200, 400, 600, 800 ], chart_scale(703)[:ticks]

    assert_equal 4, chart_scale(0)[:max]
    assert_equal [ 0, 1, 2, 3, 4 ], chart_scale(0)[:ticks]
  end

  test "curva suave começa e termina nos pontos extremos" do
    points = [ { x: 0, y: 100 }, { x: 10, y: 50 }, { x: 20, y: 80 } ]

    path = chart_smooth_path(points)

    assert path.start_with?("M 0,100")
    assert path.end_with?("20,80")
    assert_includes path, " C "
  end

  test "área fecha a curva na base" do
    points = [ { x: 0, y: 100 }, { x: 10, y: 50 }, { x: 20, y: 80 } ]

    path = chart_area_path(points, 240)

    assert path.end_with?("L 0,240 Z")
  end

  test "rótulos do eixo x incluem primeiro e último" do
    series = 30.times.map { |index| { label: index.to_s, value: 0, tooltip: "" } }

    indices = chart_x_label_indices(30, max_labels: 6)

    assert_equal 0, indices.first
    assert_equal 29, indices.last
    assert_equal 6, indices.size
  end

  test "abrevia milhares no eixo y" do
    assert_equal "17", chart_number(17)
    assert_equal "2k", chart_number(2000)
    assert_equal "1,5k", chart_number(1500)
  end

  test "geometria marca série vazia e calcula o total" do
    serie = [
      { label: "01/11", value: 0, tooltip: "0 acessos — 01/11" },
      { label: "02/11", value: 3, tooltip: "3 acessos — 02/11" }
    ]

    chart = chart_geometry(serie)

    assert_not chart[:empty]
    assert_equal 3, chart[:total]
    assert_equal 2, chart[:points].size
    assert_equal 5, chart[:gridlines].size
  end
end
