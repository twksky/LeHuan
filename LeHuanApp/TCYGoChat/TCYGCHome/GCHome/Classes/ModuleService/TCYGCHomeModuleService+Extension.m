//
//  GCHomeModuleService+Extension.m
//  GCHome
//
//  Created by alfie on 2022/1/12.
//

#import "GCHomeModuleService+Extension.h"
#import "QX9_GCHomeViewController_MY7.h"
#import "QX9_GCHomeDebugViewController_MY7.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCHomeModuleService (Extension)

/// 获取首页控制器
+ (UIViewController *)getHomeViewController {
    return QX9_GCHomeViewController_MY7.new;
}

+ (UIViewController *)getGCHomeDebugViewController {
    return QX9_GCHomeDebugViewController_MY7.new;
}


+ (void)selectAppHomeVc
{
    UIViewController * tabItemVc = [[GoChat currentVc].navigationController.viewControllers firstObject];
    [tabItemVc.navigationController popToRootViewControllerAnimated:NO];
    [tabItemVc.tabBarController.tabBar setHidden:NO];
    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeHome;
}



@end

#pragma clang diagnostic pop
