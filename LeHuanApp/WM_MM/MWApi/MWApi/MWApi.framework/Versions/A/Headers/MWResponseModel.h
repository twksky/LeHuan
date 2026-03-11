//
//  MWResponseModel.h
//  MWApi
//
//  Created by alfie on 2020/11/22.
//

#import <Foundation/Foundation.h>

@class MWResponseMetaModel;

@interface MWResponseModel : NSObject

/** 状态码 */
@property (assign, nonatomic) NSInteger           code;

/** 信息 */
@property (copy, nonatomic) NSString              *msg;

/** 返回数据，如果有自动转化模型，则data为转化后的模型数据 */
@property (strong, nonatomic) id                  data;

/** 服务器返回的原始数据，不受模型转化影响 */
@property (strong, nonatomic) id                  responseObject;

/** Meta分页信息 */
@property (strong, nonatomic) id                  meta;

/** 错误 */
@property (strong, nonatomic) NSError             *error;

/** 是否有下一页 */
- (BOOL)hasNext;

/// 是否请求成功
- (BOOL)isSuccess;

@end


@interface MWResponseMetaModel : NSObject

/** 总数 */
@property (assign, nonatomic) NSInteger      total;

/** 当前页数 */
@property (assign, nonatomic) NSInteger      currentPage;

/** 每页数量 */
@property (assign, nonatomic) NSInteger      page_size;

@end
