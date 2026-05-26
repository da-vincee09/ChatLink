defmodule ChatLinkTest do
  use ExUnit.Case
  doctest ChatLink

  test "greets the world" do
    assert ChatLink.hello() == :world
  end
end
