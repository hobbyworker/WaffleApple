import CoreGraphics
import Domain

/// 왼쪽 1440×900 (x 음수), 가운데 주 화면 1920×1080 (위에 25pt 메뉴바), 오른쪽 위로 올라간 1080×1920.
public enum SampleScreens {
    public static let left = DisplayScreen(id: 2, frame: CGRect(x: -1440, y: 180, width: 1440, height: 900),
                                           workArea: CGRect(x: -1440, y: 180, width: 1440, height: 900))
    public static let primary = DisplayScreen(id: 1, frame: CGRect(x: 0, y: 0, width: 1920, height: 1080),
                                              workArea: CGRect(x: 0, y: 25, width: 1920, height: 1055))
    public static let right = DisplayScreen(id: 3, frame: CGRect(x: 1920, y: -400, width: 1080, height: 1920),
                                            workArea: CGRect(x: 1920, y: -400, width: 1080, height: 1920))
}
