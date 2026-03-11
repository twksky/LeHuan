//
//  GCMomentDetailModel.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/17.
//

#import <Foundation/Foundation.h>
#import "QX9_GCMomentModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentDetailModel_MY7 : NSObject
//动态内容
@property (nonatomic, strong) QX9_GCMomentModel_MY7 *moment;
//是否已关注动态所有者
@property (nonatomic, assign) BOOL followed;
//是否已屏蔽
@property (nonatomic, assign) BOOL blocked;
@end

NS_ASSUME_NONNULL_END
