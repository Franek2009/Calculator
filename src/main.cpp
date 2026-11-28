#include <QApplication>
#include <QIcon>

#include "ui/CalculatorWindow.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    app.setApplicationName("OpenCalculator");
    app.setApplicationDisplayName("Open Calculator");
    app.setDesktopFileName("io.github.Franek2009.OpenCalculator");
    app.setWindowIcon(QIcon(":/branding/OpenCalculator.png"));

    CalculatorUI::CalculatorWindow window;
    window.show();

    return app.exec();
}
