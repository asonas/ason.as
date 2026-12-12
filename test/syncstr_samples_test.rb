require "minitest/autorun"
require "digest"
require "json"

class SyncstrSamplesTest < Minitest::Test
  ROOT = File.expand_path("../source/syncstr/sample/v1", __dir__)

  def test_published_snapshot_stays_compatible_with_installed_apps
    # Released clients pin these bytes. Put a changed snapshot in a new version directory.
    assert_equal "6111d5133c52baa64e5433d1cad6814e1357392fe8db98b6146f87c8657f2620", digest("library.json")
    assert_equal "b0170243b92bd3f5063b70dab0cfda55ff8bf4394576cc0bed435432c7db1585", digest("catalog.json")
    catalog = JSON.parse(File.read(File.join(ROOT, "catalog.json")))
    catalog.fetch("entries").each do |entry|
      sha = entry.fetch("sha256")
      assert_equal sha, digest("audio/#{sha}.m4a")
    end
    catalog.dig("organization", "artwork", "assets").each_key do |sha|
      assert_equal sha, digest("artwork/#{sha}.jpg")
    end
  end

  private

  def digest(path)
    Digest::SHA256.file(File.join(ROOT, path)).hexdigest
  end
end
