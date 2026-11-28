#include <QApplication>

#include "ui/CalculatorWindow.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    app.setDesktopFileName("io.github.Franek2009.Calculator");

    CalculatorUI::CalculatorWindow window;
    window.show();

    return app.exec();
}
