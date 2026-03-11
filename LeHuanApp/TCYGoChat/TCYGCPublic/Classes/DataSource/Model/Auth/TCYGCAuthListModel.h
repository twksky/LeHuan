//
//  GCAuthListModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/21.
//
// 认证状态

#import <Foundation/Foundation.h>

@class GCAuthItemModel;

//认证类型
typedef NS_ENUM(NSInteger,GCAuthType)
{
    GCAuthTypeReal, //真人
    GCAuthTypeVoice, //声音
    GCAuthTypeName, //实名
    GCAuthTypePhone, //手机

};

//认证状态
typedef NS_ENUM(NSInteger,GCAuthStatus)
{

    GCAuthStatusNone = 0, //未处理
    GCAuthStatusNo,     // 未认证
    GCAuthStatusProcess, //处理中
    GCAuthStatusFail, //认证失败
    GCAuthStatusSuccess, //认证通过

};

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCAuthListModel : NSObject

@property (nonatomic, strong) GCAuthItemModel * phone; //手机号认证状态
@property (nonatomic, strong) GCAuthItemModel * idCard; //实人认证状态
@property (nonatomic, strong) GCAuthItemModel * face; //真人认证状态
@property (nonatomic, strong) GCAuthItemModel * voice; //语音认证


@end


/// 认证项
@interface GCAuthItemModel : NSObject

/// 认证状态
@property (nonatomic, assign) GCAuthStatus status;

/// 描述
@property (nonatomic, copy) NSString * desc;

@end

NS_ASSUME_NONNULL_END
