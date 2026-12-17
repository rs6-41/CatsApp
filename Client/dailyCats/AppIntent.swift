import WidgetKit
import AppIntents
import UIKit

struct dailyCatsIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "widget.dailyCats.title" }
    static var description: IntentDescription { "widget.dailyCats.description" }
    @Parameter(title: "widget.show.ai", default: false)
    var ai:Bool
}
