#include <QCoreApplication>
#include <QDebug>
#include <QFileInfo>
#include <QTemporaryDir>

#include "infrastructure/settings/profilemanager.h"

namespace
{
bool createsPhysicalFilesForEmptyProfiles()
{
    QTemporaryDir directory;
    ProfileManager manager(directory.path());

    if (!manager.activeProfile().isEmpty()
        || !QFileInfo::exists(manager.profilePath(""))
        || !manager.setActiveProfile(""))
    {
        qCritical() << "default profile file was not created";
        return false;
    }

    const QString profileId = manager.createProfile("empty");
    if (profileId != "empty"
        || !QFileInfo::exists(manager.profilePath(profileId))
        || !manager.listProfiles().contains(profileId)
        || !manager.setActiveProfile(profileId))
    {
        qCritical() << "empty named profile file was not created";
        return false;
    }
    if (manager.hideDockIconEnabled())
    {
        qCritical() << "hide dock icon should default to false";
        return false;
    }
    manager.setHideDockIconEnabled(true);
    if (!manager.hideDockIconEnabled())
    {
        qCritical() << "hide dock icon was not persisted";
        return false;
    }
    manager.setHideDockIconEnabled(false);
    if (manager.hideDockIconEnabled())
    {
        qCritical() << "hide dock icon could not be disabled";
        return false;
    }
    return true;
}
}

int main(int argc, char *argv[])
{
    QCoreApplication application(argc, argv);
    return createsPhysicalFilesForEmptyProfiles() ? 0 : 1;
}
