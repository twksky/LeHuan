#ifdef __OBJC__
#import <UIKit/UIKit.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "GCSocketDefines.h"
#import "GCSocketIO.h"
#import "GCSocketSecurity.h"

FOUNDATION_EXPORT double GCSocketVersionNumber;
FOUNDATION_EXPORT const unsigned char GCSocketVersionString[];

