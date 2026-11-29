#include "../src/ui/Appearance.h"
#include <QCoreApplication>
#include <QSettings>
#include <QTextStream>

int main(int argc, char** argv)
{
    QCoreApplication app(argc, argv);
    const auto args = app.arguments();
    if (args.size() != 3) return 2;
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, args[1]);
    if (args[2] == "write") {
        CalculatorUI::Appearance a; a.mode = "dark"; a.palette = "forest"; a.save();
    } else if (args[2] == "read") {
        const auto a = CalculatorUI::Appearance::load();
        QTextStream(stdout) << a.mode << ":" << a.palette;
    } else return 3;
}
