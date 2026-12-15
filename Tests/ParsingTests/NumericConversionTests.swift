import Parsing
import XCTest

final class NumericConversionTests: XCTestCase {
  func testDoubleToInt() throws {
    let parser = Double.parser(of: Substring.UTF8View.self).map(.int)

    var input = "42.9 Hello"[...].utf8
    XCTAssertEqual(42, try parser.parse(&input))
    XCTAssertEqual(" Hello", String(input))

    input = "-42.9 Hello"[...].utf8
    XCTAssertEqual(-42, try parser.parse(&input))
    XCTAssertEqual(" Hello", String(input))

    for string in ["1e30", "-1e30", "nan", "inf", "-infinity"] {
      var input = string[...].utf8
      XCTAssertThrowsError(try parser.parse(&input), string) { error in
        XCTAssertTrue("\(error)".contains("Failed to convert"), "\(error)")
      }
    }
  }

  func testIntToDouble() throws {
    let conversion: Conversions.FixedWidthIntegerToBinaryFloatingPoint<Int, Double> = .double

    XCTAssertEqual(42.0, try conversion.apply(42))
    XCTAssertEqual(42, try conversion.unapply(42.9))
    XCTAssertEqual(-42, try conversion.unapply(-42.9))

    for double in [1e30, -1e30, .nan, .infinity, -.infinity] {
      XCTAssertThrowsError(try conversion.unapply(double), "\(double)") { error in
        XCTAssertTrue("\(error)".contains("Failed to convert"), "\(error)")
      }
    }
  }
}
