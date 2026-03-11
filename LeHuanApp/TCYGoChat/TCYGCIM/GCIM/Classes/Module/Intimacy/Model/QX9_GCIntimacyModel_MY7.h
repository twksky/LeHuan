//
//  GCIntimacyModel.h
//  GCIM
//
//  Created by 无涯 on 2022/8/3.
//
//  亲密度模型

#import <Foundation/Foundation.h>

@class QX9_GCIntimacyItemModel_MY7;
@interface QX9_GCIntimacyModel_MY7 : NSObject

@property (assign, nonatomic) NSInteger intimacyLevel;
@property (assign, nonatomic) CGFloat nextLevelValue;
@property (assign, nonatomic) CGFloat intimacyValue;
@property (copy, nonatomic)   NSString *intimacyInstructionUrl;
@property (assign, nonatomic) CGFloat levelStartValue;
@property (copy, nonatomic)   NSArray<QX9_GCIntimacyItemModel_MY7 *> *intimacyLevelConfigs;

@end


@interface QX9_GCIntimacyItemModel_MY7 : NSObject

@property (assign, nonatomic) NSInteger level;
@property (copy, nonatomic) NSString  *title;
@property (copy, nonatomic) NSString  *desc;
@property (copy, nonatomic) NSString  *icon;


// 奖励的图标
@property (copy, nonatomic) NSString  *rewardIcon;
@property (copy, nonatomic) NSString  *text;

// 亲密度
@property (copy, nonatomic) NSString *intimacy;

@property (assign ,nonatomic) int32_t rewardType;

@property (assign, nonatomic) int32_t rewardNum;

@end

