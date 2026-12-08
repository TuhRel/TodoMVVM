// TodoMVVMUITests.swift
// Taps through the app in an iPhone simulator for each test scenario in the assignment,
// checks the result on screen and takes screenshots.

import XCTest

final class TodoMVVMUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        // Start every test with an empty list.
        app.launchArguments = ["-resetData"]
        app.launch()
    }

    // MARK: The assignment's test scenarios

    /// Scenario 1: Add a new task. Expected: the task appears in the list.
    @MainActor
    func test1AddNewTask() {
        XCTAssertTrue(element("emptyState").waitForExistence(timeout: 10))
        checkCounts(total: 0, completed: 0, remaining: 0)
        takeScreenshot("01-empty-list")

        addTask("Buy groceries", "Milk, eggs, bread", priority: "High")
        XCTAssertTrue(reveal(toggle("Buy groceries")))
        XCTAssertTrue(app.staticTexts["Milk, eggs, bread"].exists)
        XCTAssertFalse(element("emptyState").exists)
        XCTAssertEqual(toggle("Buy groceries").value as? String, "Not completed")
        checkCounts(total: 1, completed: 0, remaining: 1)
        takeScreenshot("02-task-added")
    }

    /// Scenario 2: Add an empty task. Expected: the task is not added.
    @MainActor
    func test2EmptyTaskNotAdded() {
        let addButton = app.buttons["addTaskButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 10))
        XCTAssertFalse(addButton.isEnabled, "Add Task is off while the name is empty")

        // A description alone, or a name made only of spaces, is not enough.
        type("   ", into: "titleField")
        type("No name given", into: "descriptionField")
        XCTAssertFalse(addButton.isEnabled)
        takeScreenshot("03-empty-task-blocked")
        closeKeyboard()
        addButton.tap()

        XCTAssertTrue(reveal(element("emptyState")))
        checkCounts(total: 0, completed: 0, remaining: 0)
    }

    /// Scenarios 3 and 4: Mark a task as completed, then back to incomplete.
    /// Expected: the status updates, then returns to incomplete.
    @MainActor
    func test3MarkCompletedAndIncomplete() {
        addTask("Finish iOS homework", "MVVM to-do app", priority: "High")
        let button = toggle("Finish iOS homework")
        XCTAssertTrue(reveal(button))
        XCTAssertEqual(button.value as? String, "Not completed")

        button.tap()
        waitForValue("Completed", on: button)
        checkCounts(total: 1, completed: 1, remaining: 0)
        takeScreenshot("04-task-completed")

        button.tap()
        waitForValue("Not completed", on: button)
        checkCounts(total: 1, completed: 0, remaining: 1)
    }

    /// Scenario 5: Delete a task. Expected: the task is removed from the list.
    @MainActor
    func test4DeleteTask() {
        addTask("Call the dentist", "Book a cleaning", priority: "Low")
        addTask("Walk the dog", "", priority: "Medium")
        checkCounts(total: 2, completed: 0, remaining: 2)

        XCTAssertTrue(reveal(toggle("Call the dentist")))
        row("Call the dentist").swipeLeft()
        let delete = app.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        takeScreenshot("05-swipe-to-delete")
        delete.tap()

        waitUntilGone(toggle("Call the dentist"))
        XCTAssertTrue(reveal(toggle("Walk the dog")), "Only the swiped task is deleted")
        checkCounts(total: 1, completed: 0, remaining: 1)
    }

    /// Scenarios 6 and 7: Add multiple tasks, then complete one.
    /// Expected: all tasks appear, and the completed count updates automatically.
    @MainActor
    func test5MultipleTasksAndCompletedCount() {
        addTask("Finish iOS homework", "MVVM to-do app", priority: "High")
        addTask("Buy groceries", "Milk, eggs, bread", priority: "Medium")
        addTask("Call the dentist", "Book a cleaning", priority: "Low")
        for title in ["Finish iOS homework", "Buy groceries", "Call the dentist"] {
            XCTAssertTrue(reveal(toggle(title)), "\(title) is in the list")
        }
        checkCounts(total: 3, completed: 0, remaining: 3)

        reveal(toggle("Buy groceries"))
        toggle("Buy groceries").tap()
        checkCounts(total: 3, completed: 1, remaining: 2)
        reveal(toggle("Finish iOS homework"))
        toggle("Finish iOS homework").tap()
        checkCounts(total: 3, completed: 2, remaining: 1)
        takeScreenshot("06-multiple-tasks-counts")
    }

    // MARK: Extra credit

    /// Tasks, their completion and priority are still there after the app is closed.
    @MainActor
    func test6TasksSavedAfterRelaunch() {
        addTask("Pay rent", "Due on the 1st", priority: "High")
        addTask("Water plants", "", priority: "Low")
        reveal(toggle("Water plants"))
        toggle("Water plants").tap()
        checkCounts(total: 2, completed: 1, remaining: 1)

        app.terminate()
        app.launchArguments = []          // keep the saved file this time
        app.launch()

        XCTAssertTrue(element("totalCount").waitForExistence(timeout: 10))
        XCTAssertTrue(reveal(toggle("Pay rent")))
        XCTAssertEqual(toggle("Pay rent").value as? String, "Not completed")
        XCTAssertTrue(reveal(toggle("Water plants")))
        XCTAssertEqual(toggle("Water plants").value as? String, "Completed")
        XCTAssertTrue(app.staticTexts["Due on the 1st"].exists)
        checkCounts(total: 2, completed: 1, remaining: 1)
        takeScreenshot("07-saved-after-relaunch")
    }

    // MARK: Demo recording

    /// A slower walk through every feature, recorded as the demo video.
    /// Runs only when the workflow sets TODO_DEMO=1.
    @MainActor
    func testDemoWalkthrough() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["TODO_DEMO"] == "1",
                          "Only runs while recording the demo video")
        XCTAssertTrue(element("emptyState").waitForExistence(timeout: 10))
        caption("The app starts with an empty list. The summary shows 0 tasks.")
        pause(9)

        caption("Empty names are blocked: Add Task stays off until a name is typed.")
        type("   ", into: "titleField", slowly: true)
        pause(3)
        closeKeyboard()
        XCTAssertFalse(app.buttons["addTaskButton"].isEnabled)
        app.buttons["addTaskButton"].tap()
        pause(4)
        XCTAssertTrue(element("emptyState").exists)
        element("titleField").tap()
        element("titleField").typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3))
        pause(2)

        caption("Adding a task: name, description and priority (extra credit).")
        addTask("Finish iOS homework", "MVVM to-do app", priority: "High", slowly: true)
        pause(6)

        caption("Each task uses the same reusable row: TodoRowView.")
        addTask("Buy groceries", "Milk, eggs, bread", priority: "Medium", slowly: true)
        pause(3)
        addTask("Call the dentist", "Book a cleaning", priority: "Low", slowly: true)
        pause(3)
        addTask("Walk the dog", "Evening walk", priority: "Low", slowly: true)
        checkCounts(total: 4, completed: 0, remaining: 4)
        pause(7)

        caption("Tapping the circle marks a task completed. The summary updates automatically.")
        reveal(toggle("Buy groceries"))
        toggle("Buy groceries").tap()
        pause(6)
        reveal(toggle("Finish iOS homework"))
        toggle("Finish iOS homework").tap()
        checkCounts(total: 4, completed: 2, remaining: 2)
        pause(8)

        caption("Tapping it again marks the task incomplete.")
        toggle("Finish iOS homework").tap()
        checkCounts(total: 4, completed: 1, remaining: 3)
        pause(8)

        caption("Swipe left to delete a task.")
        reveal(toggle("Call the dentist"))
        row("Call the dentist").swipeLeft()
        pause(4)
        app.buttons["Delete"].tap()
        waitUntilGone(toggle("Call the dentist"))
        checkCounts(total: 3, completed: 1, remaining: 2)
        pause(8)

        caption("Tasks are saved on the device (extra credit). Closing and reopening the app...")
        pause(5)
        app.terminate()
        pause(3)
        app.launchArguments = []
        app.launch()
        XCTAssertTrue(element("totalCount").waitForExistence(timeout: 10))
        XCTAssertTrue(reveal(toggle("Buy groceries")))
        caption("...keeps every task, its priority and whether it is completed.")
        checkCounts(total: 3, completed: 1, remaining: 2)
        pause(10)
        caption("")
    }

    // MARK: Helpers

    /// Finds an element by its accessibility identifier, whatever type it is.
    @MainActor
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// The checkmark button of the task with this title.
    @MainActor
    private func toggle(_ title: String) -> XCUIElement {
        app.buttons["toggle-\(title)"]
    }

    /// Waits for an element, scrolling the list down (up to 4 times) if it is below the screen.
    /// Small iPhones can't show the form and every task at once.
    @MainActor
    @discardableResult
    private func reveal(_ item: XCUIElement) -> Bool {
        if item.waitForExistence(timeout: 3) && item.isHittable { return true }
        for _ in 0..<4 {
            app.collectionViews.firstMatch.swipeUp(velocity: .slow)
            if item.waitForExistence(timeout: 1) && item.isHittable { return true }
        }
        return item.exists && item.isHittable
    }

    /// The list row of the task with this title.
    @MainActor
    private func row(_ title: String) -> XCUIElement {
        app.cells.containing(.button, identifier: "toggle-\(title)").firstMatch
    }

    /// Types into a text field. Slowly types one word at a time, for the demo video.
    @MainActor
    private func type(_ text: String, into identifier: String, slowly: Bool = false) {
        let field = element(identifier)
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        if slowly {
            // One word at a time: each typeText call takes about a second on the cloud Mac.
            var words = text.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
            for index in words.indices.dropLast() { words[index] += " " }
            for word in words where !word.isEmpty {
                field.typeText(word)
            }
        } else {
            field.typeText(text)
        }
    }

    @MainActor
    private func addTask(_ title: String, _ description: String, priority: String,
                         slowly: Bool = false) {
        type(title, into: "titleField", slowly: slowly)
        if !description.isEmpty {
            type(description, into: "descriptionField", slowly: slowly)
        }
        closeKeyboard()
        if slowly { pause(1) }
        app.segmentedControls.buttons[priority].tap()
        if slowly { pause(1) }
        let addButton = app.buttons["addTaskButton"]
        XCTAssertTrue(addButton.isEnabled)
        addButton.tap()
        XCTAssertTrue(reveal(toggle(title)), "\(title) was added")
    }

    /// Hides the on-screen keyboard, if it is showing, so it can't cover the buttons.
    @MainActor
    private func closeKeyboard() {
        guard app.keyboards.count > 0 else { return }
        let done = element("keyboardDone")
        if done.exists && done.isHittable {
            done.tap()
        } else {
            // The list hides the keyboard when it is dragged.
            app.collectionViews.firstMatch.swipeDown()
        }
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "count == 0"),
                                             object: app.keyboards)
        _ = XCTWaiter().wait(for: [gone], timeout: 3)
    }

    @MainActor
    private func checkCounts(total: Int, completed: Int, remaining: Int,
                             file: StaticString = #filePath, line: UInt = #line) {
        waitForLabel("\(total)", on: element("totalCount"), file: file, line: line)
        waitForLabel("\(completed)", on: element("completedCount"), file: file, line: line)
        waitForLabel("\(remaining)", on: element("remainingCount"), file: file, line: line)
    }

    @MainActor
    private func waitForLabel(_ label: String, on item: XCUIElement,
                              file: StaticString = #filePath, line: UInt = #line) {
        wait(for: NSPredicate(format: "label == %@", label), on: item,
             "Expected the label \"\(label)\"", file: file, line: line)
    }

    @MainActor
    private func waitForValue(_ value: String, on item: XCUIElement,
                              file: StaticString = #filePath, line: UInt = #line) {
        wait(for: NSPredicate(format: "value == %@", value), on: item,
             "Expected the value \"\(value)\"", file: file, line: line)
    }

    @MainActor
    private func waitUntilGone(_ item: XCUIElement,
                               file: StaticString = #filePath, line: UInt = #line) {
        wait(for: NSPredicate(format: "exists == false"), on: item,
             "Expected the element to disappear", file: file, line: line)
    }

    @MainActor
    private func wait(for predicate: NSPredicate, on item: XCUIElement, _ message: String,
                      file: StaticString, line: UInt) {
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: item)
        XCTAssertEqual(XCTWaiter().wait(for: [expectation], timeout: 5), .completed,
                       message, file: file, line: line)
    }

    /// Prints a caption with the time, so the demo video can be captioned afterwards.
    private func caption(_ text: String) {
        print("DEMO-CAPTION|\(Date().timeIntervalSince1970)|\(text)")
    }

    private func pause(_ seconds: Double) {
        Thread.sleep(forTimeInterval: seconds)
    }

    @MainActor
    private func takeScreenshot(_ name: String) {
        // Let animations finish first.
        Thread.sleep(forTimeInterval: 1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
