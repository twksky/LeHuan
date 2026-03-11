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

#import "MWApi.h"
#import "MWApiDelegate.h"
#import "MWApiEnum.h"
#import "MWApiGroup.h"
#import "MWDownloadGroup.h"
#import "MWDownloadTask.h"
#import "MWRequestModel.h"
#import "MWResponseModel.h"

FOUNDATION_EXPORT double MWApiVersionNumber;
FOUNDATION_EXPORT const unsigned char MWApiVersionString[];

