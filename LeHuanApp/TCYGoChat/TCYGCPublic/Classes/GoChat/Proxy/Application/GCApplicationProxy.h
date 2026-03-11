//
//  GCApplicationProxy.h
//  GCPublic
//
//  Created by alfie on 2022/1/25.
//
//  APP生命周期事件管理

#import <UIKit/UIKit.h>
#import "GCWindow.h"

extern BOOL Global_F_Network_Status;
extern NSMutableDictionary *Global_F_TriggerTopDic;
extern NSMutableArray *Global_F_TriggerTopArr;
extern int Global_F_triggerTopNum;
extern int Global_F_alreadyTopNum;

//@interface GCApplicationProxy : UIResponder <UIApplicationDelegate>
@interface GCApplicationProxy : UIApplication <UIApplicationDelegate>

@property (strong, nonatomic) GCWindow *window;

@property (nonatomic,strong)NSDictionary *tempLaunchOptions;

+ (void)openLog;

+ (BOOL)gc_handleOpenURL:(NSURL *)url;

#pragma mark 全局获取application
+ (GCApplicationProxy *)applicationProxy;

- (void)initTiUiSDK;

//- (void)uploadQYUserInfo;

@property (nonatomic, assign)BOOL hasTouchScreen;

@end



