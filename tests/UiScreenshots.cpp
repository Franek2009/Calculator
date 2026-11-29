#include "../src/ui/CalculatorWindow.h"
#include <QApplication>
#include <QDir>
#include <QDialog>
#include <QTimer>
#include <QLineEdit>
#include <QPushButton>
#include <QSettings>
#include <QTemporaryDir>

int main(int argc, char** argv)
{
    QApplication app(argc, argv);
    if (argc != 2) return 1;
    QTemporaryDir settingsDir;
    if (!settingsDir.isValid()) return 2;
    QSettings::setDefaultFormat(QSettings::IniFormat);
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, settingsDir.path());
    QDir out(QString::fromLocal8Bit(argv[1]));
    if (!out.exists() && !QDir().mkpath(out.path())) return 3;
    for (const auto& mode : {QString("light"), QString("dark")}) {
        for (const auto& palette : {QString("braun"), QString("forest"), QString("ocean"), QString("graphite"), QString("royal"), QString("burgundy")}) {
            CalculatorUI::Appearance variant; variant.mode = mode; variant.palette = palette; variant.save();
            CalculatorUI::CalculatorWindow w; w.resize(480, 560); w.show(); app.processEvents();
            auto* input = w.findChild<QLineEdit*>("expressionInput");
            input->setText("12*3"); w.findChild<QPushButton*>("calculateButton")->click();
            app.processEvents();
            if (!w.grab().save(out.filePath("palette-" + mode + "-" + palette + ".png"))) return 5;
        }
        CalculatorUI::Appearance a; a.mode = mode; a.palette = "braun"; a.save();
        for (const auto& view : {QString("basic"), QString("scientific"), QString("history"), QString("error"), QString("appearance"), QString("scientific-history")}) {
            CalculatorUI::CalculatorWindow w;
            w.resize(480, view.startsWith("scientific") ? 650 : 560);
            w.show(); app.processEvents();
            auto* input = w.findChild<QLineEdit*>("expressionInput");
            input->setText("sin(pi/2)+2^3");
            w.findChild<QPushButton*>("calculateButton")->click();
            if (view.startsWith("scientific")) w.findChild<QPushButton*>("functionsModeButton")->click();
            if (view == "history" || view == "scientific-history") w.findChild<QPushButton*>("historyButton")->click();
            if (view == "error") { input->setText("1/0"); w.findChild<QPushButton*>("calculateButton")->click(); }
            if (view == "appearance") {
                QTimer::singleShot(0, [&]() {
                    auto* dialog = qobject_cast<QDialog*>(QApplication::activeModalWidget());
                    if (dialog) { dialog->grab().save(out.filePath(view + "-" + mode + ".png")); dialog->accept(); }
                });
                w.findChild<QPushButton*>("appearanceButton")->click();
                continue;
            }
            app.processEvents();
            if (!w.grab().save(out.filePath(view + "-" + mode + ".png"))) return 4;
        }
    }
}
