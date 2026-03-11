//
//  GCApi+Mine.m
//  GCPublic
//
//  Created by apple on 2022/1/12.
//

#import "GCApi+Mine.h"

#import "GCApi+Message.h"

#import "MWCache+Disk.h"
#import "GCUserDetailModel.h"
#import "GCPublic.h"
#import "GCPublic.h"
#import "GCRtcModuleService.h"
#import "GCApi+Public.h"
#import "MWDataSync+Extension.h"
#import "GCDataBase.h"
#import "GCSettingModel.h"
#import "GCBeautyModel.h"

#import "GCUserInfoModel.h"
#import "UIImage+Luban_iOS_Extension_h.h"


@implementation GCApi (Mine)

#pragma mark - 用户相关
/// 获取用户信息
- (void)getUserInfo:(int64_t)userId {
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_GetUserInfo)] makeDidSuccessHandler:^(MWResponseModel *response) {
        GCUserInfoModel *model = [GCUserInfoModel yy_modelWithJSON:response.responseObject];
        
        // 更新当前登录用户的信息
        if (MWCache.user.userId == userId) MWCache.user = model.user;
        // 编辑资料同步数据
        MWDS_Sync(model.user, avatar.nickname.school.signature.hometown.profession.height.emotionStatus.educationType.incomeLevel.weight.housingType.houseType.carType.introduction.label.voiceLen.voiceSignature.loc);
    }] makeDataClass:GCUserInfoModel.class] SOCKET];
}

/// 获取用户详情信息
- (void)getUserInfoDetailWithUserId:(int64_t)userId access:(BOOL)access {
    if (userId == 0) {
        return;
    }
    NSDictionary * param = @{
        @"userId" : @(userId),
        @"access" : @(access)
    };
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_GetUserInfoDetail)] makeWillSuccessHandler:^(MWResponseModel *response) {

    }] makeDataClass:GCUserDetailModel.class] SOCKET];
}

+(void)updateUserIntimacyTime:(TAUserModel *)model
{
    TAUserModel *dbUser = [GCDatabase getUserWithId:model.userId];
    
    if (dbUser.intiLevel == nil && model.intiLevel != nil) {
        [model updateUseLevelTime];
        return;
    }
    
    if ((dbUser.intiLevel.clientUpdateTime<=0) || (model.intiLevel.exp != dbUser.intiLevel.exp)) {
        
        [model updateUseLevelTime];

    }
}

/// 我的页面 好友 关注数等
- (void)getMyPage {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_MyPage)] SOCKET];
}

/// 获取用户封禁状态
- (void)getUserBannedStatus {
    [[self makeReqOp:GCReqop_UserStatusCheck] SOCKET];
}

- (void)getVisiteMeInfo
{
    [[self makeReqOp:GCReqOp_VisiteMeInfo] SOCKET];
}

#pragma mark- Setting

/// 美颜设置
- (void)updateBeautySetting:(NSString *)beauty {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(1),
        @"value" : NoneNullString(beauty),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_BeautySetting)] SOCKET];
}

/// 通用设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setCommontWithType:(GCSettingCommonType)type value:(int32_t)value {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : [NSNumber numberWithInt:value],
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_CommontSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
        
        GCSettingModel *model = MWCache.userSetting;
        
        switch (type) {
            case GCSettingCommonTypeAutoPlay:
                model.common.autoPlay = value;
                break;
            case GCSettingCommonTypeShowIntimacy:
                model.common.showIntimacy = value;
                break;
            case GCSettingCommonTypeShowPoint:
                model.common.showPoint = value;
                break;
            case GCSettingCommonTypeVideoRecommend:
                model.common.videoRecommend = value;
                break;
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 新消息设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setNewMsgNotiWithType:(GCSettingNtyType)type value:(int32_t)value {
    
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : [NSNumber numberWithInt:value],
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_NotiSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
            
        GCSettingModel *model = MWCache.userSetting;
        switch (type) {
            case GCSettingNtyTypeNewMsg:
                model.nty.newMsg = value;
                break;
            case GCSettingNtyTypeTopMsg:
                model.nty.topMsg = value;
                break;
            case GCSettingNtyTypeMsgDetail:
                model.nty.msgDetail = value;
                break;
            case GCSettingNtyTypeVoice:
                model.nty.voice = value;
                break;
            case GCSettingNtyTypeShake:
                model.nty.shake = value;
                break;
            case GCSettingNtyTypeCoin:
                model.nty.coin = value;
                break;
            case GCSettingNtyTypeAudioVideo:
                model.nty.audioVideo = value;
                break;
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 获取用户设置信息
- (void)getUserSetting {
    
    NSMutableDictionary * param = [NSMutableDictionary dictionary];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"charge"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"beauty"];
    
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"privacy"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"common"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"nty"];
    
    // 从缓存获取
    if (MWCache.userSetting.isUpdateSuccess) {
        MWResponseModel *model = MWResponseModel.new;
        model.code = GCResponseCodeSuccess;
        model.data = MWCache.userSetting;
        if (self.success) self.success(model);
        if (self.completion) self.completion(model);
        return;
    }
    // 从接口获取
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_GetSetting)] makeWillSuccessHandler:^(MWResponseModel *response) {
        
        
    }] makeDataClass:GCSettingModel.class] SOCKET];
}

/// 更新用户信息
/// @param type 类型 修改的内容
- (void)setUpdateUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content{
    NSString *value = @"";
    if ([content isKindOfClass:[NSString class]]) {
        value = content;
    }
    NSDictionary * param = @{
        @"filed" : @(type),
        @"value" : value,
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UpdateInfo)] SOCKET];
}

#pragma mark - 上传头像
-(void)uploadImage:(UIImage *)headerImage progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
//    NSData *imagedata = UIImagePNGRepresentation(headerImage);
    NSData *imagedata = [UIImage lubanCompressImage:headerImage];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_Common progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        LHLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}
/// 上传头像（有返回错误码的）
-(void)uploadHeaderImage:(UIImage *)headerImage progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion{
    NSData *imagedata = [UIImage lubanCompressImage:headerImage threshouldSize:200];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_Common progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        LHLog(@"%@",response);
        completion(response);
    }];
}
// 上传自我介绍图片
-(void)uploadIntroduceImage:(UIImage *)image progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
//    NSData *imagedata = UIImagePNGRepresentation(image);
    NSData *imagedata = [UIImage lubanCompressImage:image];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_Album progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        LHLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}

/// 获取语音签名状态
- (void)getVoiceSignRecordStatus{
    [[self makeReqOp:GCReqOp_VoiceSignStatus] SOCKET];
}

/// 获取语音签名文本
- (void)getVoiceSignRecordText{
    [[self makeReqOp:GCReqOp_VoiceSignText] SOCKET];
}

/// 上传语音签名
- (void)setVoiceSignRecordWithText:(NSString *)text voiceUrl:(NSString *)voiceUrl len:(int32_t)len {
    NSDictionary * param = @{
        @"text" : NoneNullString(text),
        @"voiceSrc" : NoneNullString(voiceUrl),
        @"duration": @(len)
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_VoiceSignUpload)] SOCKET];
}
// 上传语音签名文件/自定义语音搭讪语
-(void)uploadVoiceSignFileData:(NSData *)fileData progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
    [GCApi uploadFileWithData:fileData filePath:@"" fileType:GCFileTypeVoice bucketType:GCOssBucketType_VoiceSignature progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        LHLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}

/// 是否已点赞(语音签名)
/// @param userId 用户id
- (void)getVoiceSignIsPraised:(int64_t)userId {
    NSDictionary * param = @{
        @"id" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_VoiceSignIsPraised)] SOCKET];
}

/// 点赞(语音签名)
/// @param userId 用户id
- (void)voiceSignPraise:(int64_t)userId {
    NSDictionary * param = @{
        @"id" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_VoiceSignPraise)] SOCKET];
}

// 上传图片搭讪文件/自定义图片搭讪语
-(void)uploadAccostImage:(UIImage *)accostImage progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
    NSData *imagedata = [UIImage lubanCompressImage:accostImage];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_AccostImage progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        LHLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}

#pragma mark- 照片相关

/// 添加照片
/// @param src 路径
- (void)addPhotoWithSrc:(NSString *)src {
    NSDictionary * param = @{
        @"src" : src,
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoAdd)] SOCKET];
}

/// 删除照片
/// @param position 位置
- (void)deletePhotoWithPosition:(int64_t)position {
    NSDictionary * param = @{
        @"position" : @(position),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoDelete)] SOCKET];
}

/// 换顺序的两张图片的position
/// @param changeId 目标id
/// @param position 新的位置
- (void)changePhotoPosWithChangeId:(int64_t)changeId position:(int32_t)position {
    NSDictionary * param = @{
        @"changeId" : @(changeId),
        @"position": @(position),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoPozDrag)] SOCKET];
}


/// 获取个人相册图片
/// @param pos 位置
/// @param size 尺寸
/// @param userId 用户
- (void)getPhotoListWithPos:(int64_t)pos size:(int64_t)size userId:(int64_t)userId {
    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoList)] SOCKET];
}

/// 真人照片列表
- (void)getRealPhotoListWithUserId:(int64_t)userId {
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_RealPhotoList)] SOCKET];
}

#pragma mark- 认证
/// 检查阿里云设备指纹是否一致
- (void)authAliyunDeviceToken:(NSString *)deviceToken {
    /*[[[self makeParameters:@{@"fingerprintToken" : NoneNullString(deviceToken)}] makeReqOp:(GCReqOp_AuthAliyunDeviceToken)] SOCKET]*/;
}

/// 获取实名认证结果
/// @param certifyId certifyId
- (void)getIdAuthResultWithCertifyId:(NSString *)certifyId orderNo:(NSString *)orderNo {
    NSDictionary * param = @{
        @"certifyId" : NoneNullString(certifyId),
        @"orderNo" : NoneNullString(orderNo),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetAuthUserResult)] SOCKET];
}

/// 人脸认证
/// @param photo 人脸图片
- (void)getRealfaceWithPhotoUrl:(NSString *)photo {
    NSDictionary * param = @{
        @"photo" : NoneNullString(photo),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AuthUserFaceCheck)] SOCKET];
}

/// 获取认证列表
- (void)getAuthList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetMyAuthList)] SOCKET];
}


#pragma mark-

/// 获取任务列表
- (void)getTaskList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetTaskList)] SOCKET];
}

#pragma mark -- 谁看过我/我看过谁
/// 获取列表 谁看过我/我看过谁
/// @param isMine 是我发出的（YES：我看过谁）
/// @param size 分页大小
/// @param pos 上一页的访问位置(取接口返回的nextpos)
-(void)getVisitHistoryWithIsMine:(BOOL)isMine size:(int32_t)size pos:(int64_t)pos{
    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
        @"mine" : @(isMine),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetVisitHistory)] SOCKET];
}

#pragma mark- Other

/// 任务签到
- (void)taskSignIn {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_TaskSignIn)] SOCKET];
}

/// 获取任务签到列表
- (void)getSignInList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetTaskSignInList)] SOCKET];
}

/// 获取10天任务签到列表
- (void)getTenDaySignList
{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetTaskSignInListNew)] SOCKET];
}


/// 获取banner
/// @param type 类型
- (void)getBannerListWithType:(GCBannerType)type {
    NSDictionary * param = @{
        @"bt" : @(type),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetBannerList)] SOCKET];
}

#pragma mark - 搭讪语相关

// 获取用户自定义搭讪语列表
-(void)getAccostList{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_AccostList)] SOCKET];
}

/// 设置搭讪语
/// @param operateType  操作类型：增删改
/// @param accostType  搭讪类型
/// @param content  内容（文本/语音地址）
/// @param duration  语音时长(毫秒)
-(void)updateAccostWithOperateType:(GCOperateType)operateType accostType:(GCAccostType)accostType content:(NSString *)content duration:(int32_t)duration{
    NSDictionary * param = @{
        @"operate" : @(operateType),
        @"type" : @(accostType),
        @"content" : NoneNullString(content),
        @"duration" : @(duration),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UpdateAccost)] SOCKET];
}

///上传日志
- (void)uploadLogWithUrl:(NSString *)url {
    
    
}

#pragma mark - vip 相关

#pragma mark - 亲密度联系方式

// 获取联系方式
- (void)linkGetUserAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_LinkGetUserAccount)] SOCKET];
}

//设置联系方式
- (void)linkSetUserAccount:(NSString *)account
{
    [[[self makeParameters:@{@"account":account}] makeReqOp:(GCReqOp_LinkSetUserAccount)] SOCKET];
}

// 邀请用户设置联系方式
- (void)linkInviteSetAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_LinkInviteSetAccount)] SOCKET];
}



///同意发送联系方式
/// - Parameter targetId: 对方userid
- (void)agreeSendContactAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_AgreeSendContactInfo)] SOCKET];
}


/// 申请联系方式
/// - Parameter targetId: 申请联系方式
- (void)applyContactAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_ApplyContactInfo)] SOCKET];
}

// 获取守护天使积分信息
- (void)guardAngelGet:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_GuardAngelGet)] SOCKET];
}

#pragma mark -视频秀

- (void)getVideoShowInfo
{
    [[self makeReqOp:GCReqOp_GetVideoShow] SOCKET];
}

- (void)uploadVideoInfo:(NSString *)videoUrl coverUrl:(NSString *)coverUrl
{
    [[[self makeParameters:@{@"videoUrl":videoUrl,@"videoPic":coverUrl}] makeReqOp:(GCReqOp_UpVideoShow)] SOCKET];
}

#pragma mark - 我的背包

- (void)getMyAllKnapsackDatas
{
//    [[self makeReqOp:GCReqOp_GetMyAllKnapsack] SOCKET];
}


- (void)getMyAllGiftDatas
{
    [[self makeReqOp:GCReqOp_GetMyAllGift] SOCKET];
}


- (void)getMyAllPropDatas
{
    [[self makeReqOp:GCReqOp_GetMyProp] SOCKET];
}

- (void)getMyAllDecorationDatas
{
    [[self makeReqOp:GCReqOp_GetMyAllSecoration] SOCKET];
}


- (void)useDecoration:(int64_t)decorationId kind:(int64_t)kind
{
    NSDictionary * param = @{
        @"itemId" : @(decorationId),
        @"type" : @(kind),
    };
    
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetUseDecoration] SOCKET];
}

// 开宝箱
- (void)openTreasureBox
{
//    [[self makeReqOp:GCReqOp_OpenTreasureBox] SOCKET];
}


// 用户收益明细
- (void)requestUserIncomeStatics
{
    [[self makeReqOp:GCReqOp_UserIncomeStatics] SOCKET];
}


//今日活跃
- (void)requestUserActiveStatics
{
    [[self makeReqOp:GCReqOp_UserActiveStatics] SOCKET];
}
@end
