//
//  GCLoginCompleteInfoModel.h
//  GCPublic
//
//  Created by pst on 2022/1/25.
//
//  注册完善资料model
#import <Foundation/Foundation.h>
#import "GCUserModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface GCLoginCompleteInfoModel : NSObject
/** 昵称 */
@property (nonatomic, strong) NSString *nickname;
/** 头像 */
@property (nonatomic, strong) NSString *avatar;
/** 性别 */
@property (nonatomic, assign) GCGenderType gender;
/** 生日 */
@property (nonatomic, assign) int64_t birthDay;
/** 邀请码 */
@property (nonatomic, strong) NSString *inviteCode;
@end

NS_ASSUME_NONNULL_END
