//
//  GCUserInfoAuthCell.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import "QX9_GCUserInfoBaseCell_MY7.h"
@class GCUserDetailModel;

NS_ASSUME_NONNULL_BEGIN
typedef enum : NSUInteger {
    GCUserInfoAuthTypeReal, //真人
    GCUserInfoAuthTypeNameReal, //实名
    GCUserInfoAuthTypePhoneBand, //手机绑定
    GCUserInfoAuthTypeEdu, // 学历
    GCUserInfoAuthTypeCar, // 车
    GCUserInfoAuthTypeHouse, //房产
} GCUserInfoAuthType;

@interface GCUserInfoAuthCell : QX9_GCUserInfoBaseCell_MY7


/// 点击未认证回调
@property (nonatomic, copy) void(^itemClickBlk)(GCUserInfoAuthType type , BOOL isAuth);

/// 设置数据
/// @param userDetail 数据
- (void)setCellData:(GCUserDetailModel *)userDetail title:(NSString *)title;

@end

NS_ASSUME_NONNULL_END

