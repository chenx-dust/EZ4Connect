#ifndef MACOSAPP_H
#define MACOSAPP_H

#include <QtGlobal>

#include <functional>

namespace MacOSApp
{
#if defined(Q_OS_MACOS)
void installReopenHandler(std::function<void()> callback);
void setDockIconHidden(bool hidden);
void activateApplication();
#else
inline void installReopenHandler(std::function<void()>) {}
inline void setDockIconHidden(bool) {}
inline void activateApplication() {}
#endif
}

#endif // MACOSAPP_H
