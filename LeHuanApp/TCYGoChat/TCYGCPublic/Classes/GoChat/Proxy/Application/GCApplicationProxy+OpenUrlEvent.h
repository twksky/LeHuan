//
//  GCApplicationProxy+OpenUrlEvent.h
//  GCPublic
//
//  Created by xqh on 2022/6/16.
//

#import "GCApplicationProxy.h"
#import <GCPublic/GCTrackerProxy.h>

#ifdef hasOpenInstallSDK
#import <libOpenInstallSDK/OpenInstallSDK.h>
#endif


#ifdef hasOpenInstallSDK
@interface GCApplicationProxy (OpenUrlEvent) <OpenInstallDelegate>
#else
@interface GCApplicationProxy (OpenUrlEvent)
#endif


@end
