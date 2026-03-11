//
//  GCLocationModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//
// 服务端返回的位置数据模型

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCLocationModel : NSObject

//位置描述
@property (nonatomic, copy) NSString *detail;
//城市名（仅市名，不需要省份）
@property (nonatomic, copy) NSString *city;
//经度
@property (nonatomic, copy) NSString *longitude;
//纬度
@property (nonatomic, copy) NSString *latitude;

@end

NS_ASSUME_NONNULL_END
