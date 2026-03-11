//
//  GCFamilyRecommendUtil.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/26.
//

#import "QX9_GCFamilyRecommendUtil_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCFamilyRecListModel_MY7.h"


#import "QX9_GCFamilyRecAlert_MY7.h"

@implementation QX9_GCFamilyRecommendUtil_MY7

/// 推荐家族 弹窗  有家族不孤单，一键申请加入吧~
+ (void)showFamilyRecAlertNoDataBlk:(void(^)(void))noDataBlk title:(NSString *)title des:(NSString *)des {
    
    /*
     过滤当前界面所在的家族和已申请的家族。
     查找出日威望值最高的20条数据缓存在客户端，客户端随机取3条显示在这，缓存时间10分钟，在缓存有效期间不重复请求。
     */
    
    QX9_GCFamilyRecListModel_MY7 * cacheData = MWCache.recFamilys;
    if ((ServerTimestamp - cacheData.lastTime)/1000 > 60*10*1000 || !cacheData.lastTime) {
        //重新获取超过十分钟 重新获取，没有推荐内容 直接给回调
        //获取推荐项
        [[[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeDataClass:[QX9_GCFamilyRecListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                QX9_GCFamilyRecListModel_MY7 * model = response.data;
                model.lastTime = ServerTimestamp;
                MWCache.recFamilys = model;
                
                [self alertWithData:model.recommends noDataBlk:noDataBlk title:title des:des];
                
                
                
            } else {
                MWToast.showMsg(response.msg);
            }
        }] getRecommendFamilys];
        
    } else {
        
        [self alertWithData:MWCache.recFamilys.recommends noDataBlk:noDataBlk title:title des:des];
    }
    
    
   
}

+ (void)alertWithData:(NSArray <GCFamilyRecItem *> *)arr noDataBlk:(void(^)(void))noDataBlk title:(NSString *)title des:(NSString *)des {
    //随机取三条，不足三条直接获取全部
    NSArray * resultArr = [NSArray array];
    NSArray * recFamilys = [NSArray arrayWithArray:arr];
    if (recFamilys.count > 3) {
        NSMutableSet *randomSet = [[NSMutableSet alloc] init];
        while ([randomSet count] < 3) {
            int r = arc4random() % [recFamilys count];
            [randomSet addObject:[recFamilys objectAtIndex:r]];
        }
        resultArr = [randomSet allObjects];
        
    } else if (recFamilys.count > 0 && recFamilys.count <= 3) {
        resultArr = [NSArray arrayWithArray:recFamilys];
        
    } else {
        //无数据
        
    }
    
    if (resultArr.count) {
        NSArray *familyIds = [resultArr valueForKey:@"familyId"];
        /*
         交互——点击后，对当前3个家族按顺序提交申请表单。
         ①若按顺序提交，有直接加入的话，则toast提示“加入家族成功”
         ②若按顺序提交，未有直接可加入的，则toast提示“申请已提交”
         */
        
        [QX9_GCFamilyRecAlert_MY7 alertRecommendFamilysWithTitle:title.length?title:@"家族推荐" des:des itemArr:resultArr applyAllAction:^(NSArray<GCFamilyRecItem *> * _Nonnull itemArr, void (^ _Nonnull applyCallBackBlk)(void)) {
            
            
            if ([title isEqualToString:@"提示"]) {
            }
            
            
            [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
                BOOL join = [response.data[@"join"] boolValue];
                MWToast.show(join ? @"加入家族成功" : @"申请已提交");
                !applyCallBackBlk?:applyCallBackBlk();
                if (join) {
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidOneKeyJoinFamily object:nil];
                }
            }] makeFailureHandler:^(MWResponseModel *response) {
                MWToast.show(response.msg);
            }] applyJoinFamily:familyIds];

        } closeAction:^(NSInteger index) {
            
        }];
    }  else {
        
        !noDataBlk?:noDataBlk();
        
    }
    
}

@end
