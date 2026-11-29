#pragma once
#include <QString>
#include <QColor>

namespace CalculatorUI {
struct Appearance {
    QString mode = "system";
    QString palette = "braun";
    static Appearance load();
    void save() const;
    bool dark() const;
    QString styleSheet() const;
    QColor accent() const;
};
}
