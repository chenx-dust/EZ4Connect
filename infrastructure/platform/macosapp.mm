#include "macosapp.h"

#import <AppKit/AppKit.h>
#import <objc/runtime.h>

#include <cstdio>
#include <utility>

namespace
{
std::function<void()> gReopenCallback;
BOOL (*gOriginalShouldHandleReopen)(id, SEL, NSApplication *, BOOL) = nullptr;
bool gReopenHandlerInstalled = false;

BOOL ez4connectShouldHandleReopen(
    id self,
    SEL _cmd,
    NSApplication *sender,
    BOOL hasVisibleWindows)
{
    BOOL result = YES;
    if (gOriginalShouldHandleReopen != nullptr)
    {
        result = gOriginalShouldHandleReopen(self, _cmd, sender, hasVisibleWindows);
    }
    if (gReopenCallback)
    {
        gReopenCallback();
    }
    return result;
}
}

void MacOSApp::installReopenHandler(std::function<void()> callback)
{
    gReopenCallback = std::move(callback);
    if (gReopenHandlerInstalled || !gReopenCallback)
    {
        return;
    }

    @autoreleasepool
    {
        NSApplication *app = [NSApplication sharedApplication];
        id delegate = [app delegate];
        if (delegate == nil)
        {
            return;
        }

        Class delegateClass = object_getClass(delegate);
        SEL selector = @selector(applicationShouldHandleReopen:hasVisibleWindows:);
        Method existingMethod = class_getInstanceMethod(delegateClass, selector);
        if (existingMethod != nullptr)
        {
            gOriginalShouldHandleReopen = reinterpret_cast<BOOL (*)(id, SEL, NSApplication *, BOOL)>(
                method_getImplementation(existingMethod)
            );
            method_setImplementation(
                existingMethod,
                reinterpret_cast<IMP>(ez4connectShouldHandleReopen)
            );
        }
        else
        {
            char typeEncoding[16];
            std::snprintf(
                typeEncoding,
                sizeof(typeEncoding),
                "%s@:@%s",
                @encode(BOOL),
                @encode(BOOL)
            );
            class_addMethod(
                delegateClass,
                selector,
                reinterpret_cast<IMP>(ez4connectShouldHandleReopen),
                typeEncoding
            );
        }
        gReopenHandlerInstalled = true;
    }
}

void MacOSApp::setDockIconHidden(bool hidden)
{
    @autoreleasepool
    {
        NSApplication *app = [NSApplication sharedApplication];
        if (app == nil)
        {
            return;
        }

        const NSApplicationActivationPolicy targetPolicy = hidden
            ? NSApplicationActivationPolicyAccessory
            : NSApplicationActivationPolicyRegular;
        if ([app activationPolicy] != targetPolicy)
        {
            [app setActivationPolicy:targetPolicy];
        }
    }
}

void MacOSApp::activateApplication()
{
    @autoreleasepool
    {
        NSApplication *app = [NSApplication sharedApplication];
        if (app == nil)
        {
            return;
        }

        if (@available(macOS 14.0, *))
        {
            [app activate];
        }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        [app activateIgnoringOtherApps:YES];
#pragma clang diagnostic pop
    }
}
