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

#import "MWAmrFileTool.h"
#import "MWAmrRecordConfig.h"
#import "MWAmrRecordDefines.h"
#import "MWAmrRecordManger.h"
#import "MWAmrRecord.h"

FOUNDATION_EXPORT double MWAmrRecordVersionNumber;
FOUNDATION_EXPORT const unsigned char MWAmrRecordVersionString[];

