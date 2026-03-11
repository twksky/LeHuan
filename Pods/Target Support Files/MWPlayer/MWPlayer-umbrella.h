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

#import "MWAudioItem+Extension.h"
#import "MWAudioItem.h"
#import "MWAudioPlayer.h"
#import "MWPlayer.h"
#import "MWPlayerDefine.h"
#import "MWPlayerItem.h"

FOUNDATION_EXPORT double MWPlayerVersionNumber;
FOUNDATION_EXPORT const unsigned char MWPlayerVersionString[];

