//
//  GCModuleProxy.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  组件代理实现

#import <Foundation/Foundation.h>
#import "GCPublic.h"
#import <GCPublic/QX9_GCIAPManager_MY7.h>
#import <AFBrowser/AFBrowserViewController.h>

@interface GCModuleProxy : NSObject <MWToastDelegate, MWPageStateMakerDelegate, MWAlerterDelegate,QX9_GCIAPManagerDelegate_MY7, AFBrowserLoaderDelegate>

@end


