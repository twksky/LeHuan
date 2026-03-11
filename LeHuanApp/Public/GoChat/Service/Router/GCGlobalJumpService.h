//
//  GCGlobalJumpService.h
//  GCPublic
//
//  Created by HuanZheng on 2022/6/8.
//
// 全局通用跳转
// 文档地址 http://182.92.161.213:8999/pages/viewpage.action?pageId=19642878

#import <Foundation/Foundation.h>

/// 跳转类型
typedef NS_ENUM(NSUInteger, GCGlobalJumpType) {
    GCGlobalJumpTypeNative,  //原生
    GCGlobalJumpTypeH5,      //H5
};


NS_ASSUME_NONNULL_BEGIN

@interface GCGlobalJumpModel : NSObject

/// 跳转类型
@property (nonatomic, assign) GCGlobalJumpType jumpType;

/// 跳转地址
@property (nonatomic, copy) NSString *jumpUrl;

/// 跳转参数
@property (nonatomic, copy) NSDictionary *_Nullable exParam;

/// 初始化
- (instancetype)initWithJumpType:(GCGlobalJumpType)jumpType jumpUrl:(NSString *)jumpUrl exParam:(NSDictionary *_Nullable)exParam;

@end

@interface GCGlobalJumpService : NSObject

/// 通用跳转
/// @param jumpModel 跳转参数
+ (void)jumpWithModel:(GCGlobalJumpModel *)jumpModel;

@end

NS_ASSUME_NONNULL_END
