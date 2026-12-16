pragma Singleton
import QtQuick

// App-wide UI events. Screens request navigation, toasts and overlays through
// here so they don't depend on ids inside Main.qml.
QtObject {
    signal navigateRequested(string screenId)
    signal toastRequested(string message, string tone, string iconName)
    signal notificationsRequested()

    function navigate(screenId) { navigateRequested(screenId) }
    function toast(message, tone, iconName) { toastRequested(message, tone || "accent", iconName || "check") }
    function openNotifications() { notificationsRequested() }
}
