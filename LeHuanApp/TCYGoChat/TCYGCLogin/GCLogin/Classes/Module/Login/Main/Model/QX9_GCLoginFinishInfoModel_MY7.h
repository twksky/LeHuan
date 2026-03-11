//
//  GCLoginFinishInfoModel.h
//  GCLogin
//
//  Created by pst on 2022/1/20.
//
//  自定义模型 - 登录完善资料
#import <Foundation/Foundation.h>
#import <GCPublic/GCApi+Login.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLoginFinishInfoModel_MY7 : NSObject
/** 昵称 */
@property (nonatomic, strong) NSString *nickname;
/** 性别 */
@property (nonatomic, assign) GCGenderType gender;
/** 生日，毫秒时间戳 */
@property (nonatomic, assign) int64_t  birthDay;
/** 邀请码 */
@property (nonatomic, strong) NSString *inviteCode;
/** 用户头像 */
@property (nonatomic, strong) NSString *avatar;

@property (nonatomic, strong) NSString *invitatioCode;


// 临时男性用户昵称
//@property (nonatomic, strong) NSString *maleNickname;


@end

NS_ASSUME_NONNULL_END
