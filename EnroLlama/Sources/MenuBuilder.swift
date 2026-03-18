import AppKit

/// Adds our menu items to the menu bar. Tries to augment the SwiftUI File menu first,
/// falls back to creating a full menu bar if needed.
final class MenuBuilder {

    /// Install menu items. Returns true if File menu was found and items were added.
    @discardableResult
    static func installMenus(appDelegate: AppDelegate) -> Bool {
        guard let mainMenu = NSApp.mainMenu else {
            installMenusFromScratch(appDelegate: appDelegate)
            return true
        }

        // Find the File menu (usually index 1, after App menu)
        var fileMenu: NSMenu?
        for item in mainMenu.items {
            if let submenu = item.submenu {
                if submenu.title == "File" || item.title == "File" {
                    fileMenu = submenu
                    break
                }
            }
        }
        if fileMenu == nil, mainMenu.items.count > 1, let fallbackSubmenu = mainMenu.items[1].submenu {
            fileMenu = fallbackSubmenu
        }

        guard let fileMenu = fileMenu else {
            installMenusFromScratch(appDelegate: appDelegate)
            return true
        }

        // Avoid adding duplicates
        if fileMenu.items.contains(where: { $0.title == "Create New" }) {
            return true
        }

        // Insert our items at the top of the File menu
        let insertIndex = 0

        let createNewItem = NSMenuItem(title: "Create New", action: #selector(AppDelegate.createNew), keyEquivalent: "n")
        createNewItem.target = appDelegate
        fileMenu.insertItem(createNewItem, at: insertIndex)

        let openItem = NSMenuItem(title: "Open...", action: #selector(AppDelegate.openFile), keyEquivalent: "o")
        openItem.target = appDelegate
        fileMenu.insertItem(openItem, at: insertIndex + 1)

        fileMenu.insertItem(NSMenuItem.separator(), at: insertIndex + 2)

        let saveItem = NSMenuItem(title: "Save", action: #selector(AppDelegate.save), keyEquivalent: "s")
        saveItem.target = appDelegate
        fileMenu.insertItem(saveItem, at: insertIndex + 3)

        let exportItem = NSMenuItem(title: "Export as Script...", action: #selector(AppDelegate.exportScript), keyEquivalent: "E")
        exportItem.target = appDelegate
        fileMenu.insertItem(exportItem, at: insertIndex + 4)

        fileMenu.insertItem(NSMenuItem.separator(), at: insertIndex + 5)
        return true
    }

    /// Build a minimal menu bar from scratch when SwiftUI doesn't provide one.
    private static func installMenusFromScratch(appDelegate: AppDelegate) {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenuItem.submenu = appMenu
        let appName = (Bundle.main.infoDictionary?["CFBundleName"] as? String) ?? ProcessInfo.processInfo.processName
        appMenu.addItem(withTitle: "Quit \(appName)", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        let fileMenuItem = NSMenuItem(title: "File", action: nil, keyEquivalent: "")
        mainMenu.addItem(fileMenuItem)
        let fileMenu = NSMenu(title: "File")
        fileMenuItem.submenu = fileMenu

        func addItem(_ title: String, _ action: Selector, _ keyEquivalent: String) {
            let menuItem = NSMenuItem(title: title, action: action, keyEquivalent: keyEquivalent)
            menuItem.target = appDelegate
            fileMenu.addItem(menuItem)
        }

        addItem("Create New", #selector(AppDelegate.createNew), "n")
        addItem("Open...", #selector(AppDelegate.openFile), "o")
        fileMenu.addItem(NSMenuItem.separator())
        addItem("Save", #selector(AppDelegate.save), "s")
        addItem("Export as Script...", #selector(AppDelegate.exportScript), "E")

        NSApp.mainMenu = mainMenu
    }
}
