#include "Appearance.h"
#include <QApplication>
#include <QPalette>
#include <QSettings>
#include <QStringList>
#include <QStyleHints>
#include <cmath>

namespace CalculatorUI {
namespace {
const QStringList modes{"light", "dark", "system"};
const QStringList names{"braun", "forest", "ocean", "graphite", "royal", "burgundy"};
const QStringList accents{"#C56627", "#15803D", "#2563EB", "#666666", "#7C3AED", "#A23B46"};
}
Appearance Appearance::load() {
    QSettings settings(QSettings::IniFormat, QSettings::UserScope, "Franek2009", "OpenCalculator");
    Appearance a;
    const auto m = settings.value("appearance/mode", "system").toString();
    const auto p = settings.value("appearance/palette", "braun").toString();
    if (modes.contains(m)) a.mode = m;
    if (names.contains(p)) a.palette = p;
    return a;
}
void Appearance::save() const {
    QSettings settings(QSettings::IniFormat, QSettings::UserScope, "Franek2009", "OpenCalculator");
    settings.setValue("appearance/mode", mode);
    settings.setValue("appearance/palette", palette);
}
bool Appearance::dark() const {
    if (mode == "dark") return true;
    if (mode == "light") return false;
#if QT_VERSION >= QT_VERSION_CHECK(6, 5, 0)
    auto scheme = qApp->styleHints()->colorScheme();
    if (scheme != Qt::ColorScheme::Unknown) return scheme == Qt::ColorScheme::Dark;
#endif
    return qApp->palette().color(QPalette::Window).lightness() < 128;
}
QColor Appearance::accent() const { int i = names.indexOf(palette); return QColor(accents.value(i < 0 ? 0 : i)); }
QString Appearance::styleSheet() const {
    const bool d = dark();
    const QColor a = accent();
    const QColor background(d ? "#202220" : "#F4F4F0");
    const auto blend = [](const QColor& base, const QColor& tint, qreal amount) {
        return QColor::fromRgbF(base.redF() * (1-amount) + tint.redF() * amount,
                                base.greenF() * (1-amount) + tint.greenF() * amount,
                                base.blueF() * (1-amount) + tint.blueF() * amount);
    };
    const QColor surface = blend(QColor(d ? "#2A2D2A" : "#ECECE6"), a, .07);
    const QColor display = d ? QColor("#303B32") : QColor("#BEC6B7");
    const QColor tinted = QColor::fromRgbF(display.redF() * .88 + a.redF() * .12, display.greenF() * .88 + a.greenF() * .12, display.blueF() * .88 + a.blueF() * .12);
    const QColor button = blend(QColor(d ? "#414441" : "#333333"), a, .08);
    const auto linear = [](qreal x) { return x <= .04045 ? x / 12.92 : std::pow((x + .055) / 1.055, 2.4); };
    const qreal luminance = .2126 * linear(a.redF()) + .7152 * linear(a.greenF()) + .0722 * linear(a.blueF());
    const QString onAccent = (1.05 / (luminance + .05) >= (luminance + .05) / .05) ? "#FFFFFF" : "#171717";
    const QColor text(d ? "#F4F4F0" : "#171717");
    const QColor displayText(d ? "#F4F4F0" : "#171717");
    return QString(R"(
        QMainWindow, QWidget#centralWidget, QDialog { background: %1; color: %2; }
        QDialog QLabel { color: %2; }
        QComboBox { background: %4; color: %2; border: 1px solid %7; padding: 5px; }
        QComboBox QAbstractItemView { background: %4; color: %2; selection-background-color: %7; selection-color: %13; }
        QFrame#displayPanel { background: %3; border: 0; border-radius: 5px; }
        QFrame#historyPanel { background: %4; border-left: 1px solid %5; }
        QLabel#historyTitle { color: %2; font-size: 17px; font-weight: 600; }
        QLabel#historyEmptyLabel { color: %2; }
        QListWidget#historyList { background: %4; color: %2; border: 0; outline: none; }
        QLineEdit#expressionInput, QLineEdit#resultDisplay { background: transparent; color: %6; border: 0; padding: 4px; selection-background-color: #344840; selection-color: #FFFFFF; }
        QLineEdit#expressionInput { min-height: 34px; font-size: 16px; }
        QLineEdit#expressionInput:focus { border-bottom: 2px solid %7; }
        QLineEdit#resultDisplay { min-height: 44px; font-size: 34px; font-weight: 600; }
        QLabel#messageLabel { color: %6; font-size: 13px; }
        QLabel#messageLabel[messageType="error"] { color: %8; font-weight: 600; }
        QPushButton { min-height: 38px; border: 1px solid %9; border-radius: 4px; background: %9; color: white; font-size: 18px; }
        QPushButton:hover { background: %10; border-color: %10; }
        QPushButton:pressed { background: %11; }
        QPushButton:focus { border: 2px solid %7; }
        QPushButton:disabled { background: %4; color: %12; border-color: %4; }
        QPushButton[buttonRole="mode"] { min-height: 30px; background: %4; color: %2; border-color: %4; font-size: 13px; }
        QPushButton[buttonRole="mode"]:hover { border-color: %7; }
        QPushButton[buttonRole="mode"]:checked { background: %14; color: %15; border-color: %14; }
        QPushButton[buttonRole="mode"]:checked:focus { border: 2px solid %7; }
        QPushButton[buttonRole="calculate"] { background: %7; border-color: %7; color: %13; font-weight: 600; }
        QPushButton[buttonRole="calculate"]:hover { border: 2px solid %13; }
        QPushButton[buttonRole="calculate"]:pressed { background: %11; color: white; }
        QPushButton[buttonRole="calculate"]:focus { border: 2px solid %13; }
    )").arg(background.name()).arg(text.name()).arg(tinted.name()).arg(surface.name())
       .arg(a.name()).arg(displayText.name()).arg(a.name()).arg(d ? "#FFB4AB" : "#8B1C1C")
       .arg(button.name()).arg(button.lighter(125).name()).arg(button.darker(125).name())
       .arg(d ? "#A8ADA8" : "#666666").arg(onAccent)
       .arg(d ? "#E3E6DF" : "#303630").arg(d ? "#171717" : "#FFFFFF");
}
}
