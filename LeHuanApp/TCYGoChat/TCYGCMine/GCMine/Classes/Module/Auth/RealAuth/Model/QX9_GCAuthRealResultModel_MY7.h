//
//  GCAuthRealResultModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/17.
//
// 真人认证结果

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuthRealResultModel_MY7 : NSObject

/// 是否通过
@property (nonatomic, assign) BOOL pass;

/// 分数
@property (nonatomic, assign) double score;

/// 信息
@property (nonatomic, copy) NSString * msg;

/// 错误码 419 未检测出人脸
@property (nonatomic, assign) int  code;


@end

NS_ASSUME_NONNULL_END
