from pathlib import Path
import sys
root = Path(sys.argv[1])
a = (root / "InteractiveDiamondLayer.swift").read_text()
b = (root / "InteractiveDiamondView.swift").read_text()
style = a[a.index("struct DiamondStyle:"):a.index("struct DiamondPose {")]
enum = b[b.index("public enum Appearance:"):b.index("public enum ExpansionStyle")].strip()
assert style.count("typealias Appearance = InteractiveDiamondView.Appearance") == 1
(root / "Types.swift").write_text("import Foundation\n" + style.replace("typealias Appearance = InteractiveDiamondView.Appearance", enum))
