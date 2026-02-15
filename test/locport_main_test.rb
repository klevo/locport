# frozen_string_literal: true

class LocportMainTest < Minitest::Test
  def test_default_task_is_list
    assert_equal "list", Locport::Main.default_task
  end

  def test_port_prints_port_when_found
    indexer = Minitest::Mock.new
    indexer.expect :port_for_address, 30000, ["https://alpha.localhost/foo"]
    main = build_main(indexer)

    out, err = capture_io do
      main.port("https://alpha.localhost/foo")
    end

    assert_equal "30000\n", out
    assert_empty err
    indexer.verify
  end

  def test_port_exits_with_non_zero_and_empty_output_when_not_found
    indexer = Minitest::Mock.new
    indexer.expect :port_for_address, nil, ["https://missing.localhost"]
    main = build_main(indexer)

    out, err = capture_io do
      error = assert_raises(SystemExit) do
        main.port("https://missing.localhost")
      end
      assert_equal 1, error.status
    end

    assert_empty out
    assert_empty err
    indexer.verify
  end

  private
    def build_main(indexer)
      main = Locport::Main.new
      main.define_singleton_method(:indexer) { indexer }
      main
    end
end
