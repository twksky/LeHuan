//
//  GCEditInfoUpdateLocalUserInfoTool.h
//  GCMine
//
//  Created by pst on 2022/2/7.
//
//  更新本地用户数据工具类
#import <Foundation/Foundation.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 : NSObject
/**
 *  更新本地用户信息
 */
+(void)updateLocalUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content;
@end

NS_ASSUME_NONNULL_END
