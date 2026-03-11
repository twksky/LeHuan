//
//  GCApi+Mine.h
//  GCPublic
//
//  Created by apple on 2022/1/12.
//
//  我的模块接口

#import "GCApi.h"


@interface GCApi (Mine)

#pragma mark - 用户信息相关
/// 获取用户基础信息
- (void)getUserInfo:(int64_t)userId;

/// 获取用户详情信息
///  access 查看用户首页 YES
- (void)getUserInfoDetailWithUserId:(int64_t)userId access:(BOOL)access;

/// 我的页面 好友 关注数等
- (void)getMyPage;

/// 获取谁看过我数量
- (void)getVisiteMeInfo;

/// 获取用户封禁状态
- (void)getUserBannedStatus;

#pragma mark- Setting

/// 美颜设置
- (void)updateBeautySetting:(NSString *)beauty;

/// 通用设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setCommontWithType:(GCSettingCommonType)type value:(int32_t)value;

/// 新消息设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setNewMsgNotiWithType:(GCSettingNtyType)type value:(int32_t)value;

/// 获取用户设置信息
- (void)getUserSetting;

/// 更新用户信息
/// @param type 类型 修改的内容
- (void)setUpdateUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content;

#pragma mark- C

#pragma mark-
/// 上传头像
-(void)uploadImage:(UIImage *)headerImage progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion;
/// 上传头像（有返回错误码的）
-(void)uploadHeaderImage:(UIImage *)headerImage progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion;

// 上传自我介绍图片
-(void)uploadIntroduceImage:(UIImage *)image progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion;

/// 获取语音签名状态
- (void)getVoiceSignRecordStatus;

/// 获取语音签名文本
- (void)getVoiceSignRecordText;

/// 上传语音签名
- (void)setVoiceSignRecordWithText:(NSString *)text voiceUrl:(NSString *)voiceUrl len:(int32_t)len;

// 上传语音签名文件
-(void)uploadVoiceSignFileData:(NSData *)fileData progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion;

/// 是否已点赞(语音签名)
/// @param userId 用户id
- (void)getVoiceSignIsPraised:(int64_t)userId;

/// 点赞(语音签名)
/// @param userId 用户id
- (void)voiceSignPraise:(int64_t)userId;


// 上传图片搭讪文件/自定义图片搭讪语
-(void)uploadAccostImage:(UIImage *)accostImage progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion;

#pragma mark- 照片相关

/// 添加照片
/// @param src 路径
- (void)addPhotoWithSrc:(NSString *)src;

/// 删除照片
/// @param position 位置
- (void)deletePhotoWithPosition:(int64_t)position;

/// 换顺序的两张图片的position
/// @param changeId 目标id
/// @param position 新的位置
- (void)changePhotoPosWithChangeId:(int64_t)changeId position:(int32_t)position;


/// 获取个人相册图片
/// @param pos 位置
/// @param size 尺寸
/// @param userId 用户
- (void)getPhotoListWithPos:(int64_t)pos size:(int64_t)size userId:(int64_t)userId;


/// 真人照片列表
- (void)getRealPhotoListWithUserId:(int64_t)userId;
#pragma mark- 认证
/// 检查阿里云设备指纹是否一致
- (void)authAliyunDeviceToken:(NSString *)deviceToken;

/// 获取实名认证结果
/// @param certifyId certifyId
- (void)getIdAuthResultWithCertifyId:(NSString *)certifyId orderNo:(NSString *)orderNo;

/// 人脸认证
/// @param photo 人脸图片
- (void)getRealfaceWithPhotoUrl:(NSString *)photo;


/// 获取认证列表
- (void)getAuthList;


/// 获取任务列表
- (void)getTaskList;

#pragma mark -- 谁看过我/我看过谁
/// 获取列表 谁看过我/我看过谁
/// @param isMine 是我发出的（YES：我看过谁）
/// @param size 分页大小
/// @param pos 上一页的访问位置(取接口返回的nextpos)
-(void)getVisitHistoryWithIsMine:(BOOL)isMine size:(int32_t)size pos:(int64_t)pos;

#pragma mark- Other

/// 任务签到
- (void)taskSignIn;

/// 获取任务签到列表
- (void)getSignInList;

- (void)getTenDaySignList;

/// 获取banner
/// @param type 类型
- (void)getBannerListWithType:(GCBannerType)type;

#pragma mark - 搭讪语相关

// 获取用户自定义搭讪语列表
-(void)getAccostList;

/// 设置搭讪语
/// @param operateType  操作类型：增删改
/// @param accostType  搭讪类型
/// @param content  内容（文本/语音地址）
/// @param duration  语音时长(毫秒)
-(void)updateAccostWithOperateType:(GCOperateType)operateType accostType:(GCAccostType)accostType content:(NSString *)content duration:(int32_t)duration;


- (void)uploadLogWithUrl:(NSString *)url;

#pragma mark - 亲密度联系方式

// 获取联系方式
- (void)linkGetUserAccount:(int64_t)targetId;

//设置联系方式
- (void)linkSetUserAccount:(NSString *)account;

// 邀请用户设置联系方式
- (void)linkInviteSetAccount:(int64_t)targetId;

///同意发送联系方式
/// - Parameter targetId: 对方userid
- (void)agreeSendContactAccount:(int64_t)targetId;

/// 申请联系方式
/// - Parameter targetId: 申请联系方式
- (void)applyContactAccount:(int64_t)targetId;

// 获取守护天使积分信息
- (void)guardAngelGet:(int64_t)targetId;


#pragma mark -视频秀

- (void)getVideoShowInfo;

- (void)uploadVideoInfo:(NSString *)videoUrl coverUrl:(NSString *)coverUrl;


#pragma mark - 我的背包

//- (void)getMyAllKnapsackDatas;

- (void)getMyAllGiftDatas;

- (void)getMyAllPropDatas;

- (void)getMyAllDecorationDatas;

// 开宝箱
- (void)openTreasureBox;

#pragma mark - 提现

- (void)useDecoration:(int64_t)decorationId kind:(int64_t)kind;


// 用户收益明细
- (void)requestUserIncomeStatics;

//今日活跃
- (void)requestUserActiveStatics;
@end



