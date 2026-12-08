import AppKit

/// Search field shown as a menu item. The menu keeps arrow keys and Return for navigation;
/// everything typed goes into the field.
final class MenuSearchView: NSView, NSSearchFieldDelegate {
    private static let placeholder = "Type to filter projects"
    private let searchField = MenuSearchField()
    private let onChange: (String) -> Void

    init(onChange: @escaping (String) -> Void) {
        self.onChange = onChange
        super.init(frame: NSRect(x: 0, y: 0, width: 240, height: 30))
        autoresizingMask = [.width]

        searchField.placeholderString = Self.placeholder
        searchField.delegate = self
        searchField.translatesAutoresizingMaskIntoConstraints = false
        addSubview(searchField)

        NSLayoutConstraint.activate([
            searchField.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            searchField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            searchField.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Focus the field whenever the menu opens, so typing filters right away.
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(searchField)
    }

    func clear() {
        searchField.stringValue = ""
        searchField.placeholderString = Self.placeholder
    }

    /// The search field's own incremental action waits for the default run loop mode, which
    /// does not run while the menu is open; text changes arrive here right away.
    func controlTextDidChange(_ obj: Notification) {
        searchFieldChanged()
    }

    func searchFieldDidEndSearching(_ sender: NSSearchField) {
        searchFieldChanged()
    }

    private func searchFieldChanged() {
        onChange(searchField.stringValue)
    }
}

private final class MenuSearchField: NSSearchField {
    override class var cellClass: AnyClass? {
        get { MenuSearchFieldCell.self }
        set {}
    }
}

private final class MenuSearchFieldCell: NSSearchFieldCell {
    private let editor: MenuFieldEditor = {
        let editor = MenuFieldEditor()
        editor.isFieldEditor = true
        return editor
    }()

    override func fieldEditor(for controlView: NSView) -> NSTextView? {
        editor
    }
}

/// Menu windows never become key, and AppKit hides the caret outside the key window.
private final class MenuFieldEditor: NSTextView {
    override var shouldDrawInsertionPoint: Bool { true }

    override func becomeFirstResponder() -> Bool {
        let accepted = super.becomeFirstResponder()
        updateInsertionPointStateAndRestartTimer(true)
        return accepted
    }

    /// A click into the field hides the placeholder; `MenuSearchView.clear()` restores it.
    override func mouseDown(with event: NSEvent) {
        (delegate as? NSSearchField)?.placeholderString = nil
        super.mouseDown(with: event)
    }
}
