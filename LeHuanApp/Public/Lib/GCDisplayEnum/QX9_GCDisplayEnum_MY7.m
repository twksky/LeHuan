//
//  GCDisplayEnum.m
//  GCPublic
//
//  Created by apple on 2022/1/17.
//

#import "QX9_GCDisplayEnum_MY7.h"
#import "GCMessage.h"

@implementation QX9_GCDisplayEnum_MY7

#pragma mark - 🌺🌺🌺OP描述
+ (NSString *)displayOption:(GCReqOp)option {
    switch (option) {
            
#pragma mark - 登录注册
        case GCReqOp_SendVerificationCode: return @"发送短信验证码";
        case GCReqOp_LoginAndRegister: return @"登录注册";
        case GCReqOp_Logout: return @"退出登录";
        case GCReqOp_LoginInfo: return @"第三方授权登录信息";
        case GCReqOp_SetPassword: return @"设置、修改密码";
        case GCReqOp_BindPhone: return @"绑定、修改手机号";
        case GCReqOp_PerfectInfo: return @"完善资料";
        case GCReqOp_LoginByToken: return @"Token登录";
        case GCReqOp_UpdateInfo: return @"修改用户资料";
            
#pragma mark - 消息
        case GCReqOp_SendMsg: return @"发送单聊消息";
        
        case GCReqOp_MarkMsgAsRead: return @"标记消息已读";
        case GCReqOp_RecallMessage:  return @"撤回消息";
        case GCReqOp_GetOfflineConversations: return @"获取离线会话列表";
        case GCReqOp_GetSystemHistory: return @"获取系统通知历史消息";

        case GCReqOp_IceBreakList: return @"破冰列表";
            
#pragma mark - 首页
        case GCReqOp_GetHomeList: return @"获取首页推荐、附件列表";
            
#pragma mark - 我的
        case GCReqOp_AccountExist: return @"账号是否存在";
        case GCReqOp_VoiceSignStatus: return @"获取语音签名状态";
        case GCReqOp_VoiceSignText: return @"获取语音签名文本";
        case GCReqOp_VoiceSignUpload: return @"上传语音签名";
        case GCReqOp_GetAuthUserToken: return @"获取实名认证token";
        case GCReqOp_GetAuthUserResult: return @"获取实名认证结果";
        case GCReqOp_AuthUserFaceCheck: return @"头像与人脸比对";

        case GCReqOp_VoiceSignPraise: return @"点赞(语音签名)";
        case GCReqOp_VoiceSignIsPraised: return @"是否已点赞(语音签名)";
        case GCReqOp_GetMyAuthList: return @"我的认证列表";
        
        case GCReqOp_TaskSignIn: return @"签到";
        case GCReqOp_GetTaskSignInList: return @"签到奖励列表";
        case GCReqOp_SetInviteCode: return @"填写邀请码";

        case GCReqOp_VisiteMeInfo:return @"谁看过我";
#pragma mark - Rtc
//        case GCReqOp_StartAudioMatch: return @"开始音视频匹配";
        case GCReqOp_EndMatch: return @"停止音视频匹配";
        
        case GCReqOp_MatchInfo: return @"获取速配检查信息";
        case GCReqOp_HeartBeat: return @"心跳";
        case GCReqOp_OssConfig: return @"获取Oss配置";
        case GCReqOp_AgoraToken: return @"创建房间、获取声网Token";
        case GCReqOp_GetUserInfo: return @"获取用户信息";
        case GCReqOp_RtcInfo: return @"获取通话信息";
        case GCReqOp_RtcStart: return @"通话开始计费";
        case GCReqOp_RtcEnd: return @"通话结束计费";
        case GCReqOp_RtcPing: return @"通话心跳";
            
#pragma mark - 家族语聊房
       
#pragma mark - 娱乐语聊房
       
#pragma mark - 动态
        case GCReqOp_LikeUser: return @"发送心动";
        case GCReqOp_MomentPublish: return @"发布动态";
        case GCReqOp_MomentDelete: return @"删除动态";
        case GCReqOp_MomentLike: return @"点赞动态";
        case GCReqOp_MomentAddComment: return @"评论动态";
        case GCReqOp_MomentDeleteComment: return @"删除评论";
        case GCReqOp_MomentRecommendList: return @"推荐动态列表";
        case GCReqOp_MomentSameCityList: return @"同城动态列表";
        case GCReqOp_MomentLatestList: return @"最新动态列表";
        case GCReqOp_MomentAttentionList: return @"获取关注动态列表";
        case GCReqOp_MomentPersonalList: return @"获取个人动态列表";
        case GCReqOp_MomentCommentList: return @"获取动态评论列表";
        case GCReqOp_MomentMessageList: return @"获取动态消息列表";
        case GCReqOp_MomentMessageMark: return @"动态消息标记";
        case GCReqOp_MomentDetail: return @"获取动态详情";
        case GCReqOp_MomentLikeUserList: return @"获取点赞动态的用户列表";
        case GCReqOp_MomentRedDotClear:  return @"清除关注动态列表红点";
            
#pragma mark - 互动交友
        case GCReqOp_ApplyVideoRecommend: return @"申请视频推荐";
        case GCReqOp_GetVideoRecommendList: return @"获取推荐视频列表";
        case GCReqOp_GetVideoRecommendUser: return @"获取一个视频推荐用户";
        case GCReqOp_GetVideoRecommendInfo: return @"获取个人推荐视频信息";
            
            
        case GCReqOp_GiftSync:
            return @"同步所有礼物数据";
            
        case GCReqOp_GiftWall:
            return @"获取用户礼物墙";

        case GCReqOp_GetUserInfoDetail:
            return @"获取用户首页信息";
            
        case GCReqOp_GetUserInfoMoment:
            return @"获取用户首页动态";

        case GCReqOp_GetCloseRelationList:
            return @"亲密列表";
            
        case GCReqOp_GetFriendList:
            return @"好友列表";
            
        case GCReqOp_GetAttentionList:
            return @"关注列表";
            
        case GCReqOp_GetFansList:
            return @"粉丝列表";
        
        case GCReqOp_PayAttention:
            return @"关注";
            
        case GCReqOp_CancelAttention:
            return @"取消关注";
            
        case GCReqOp_RemoveFans:
            return @"移除粉丝";
            
        case GCReqOp_RemoveIntimacy:
            return @"移出亲密";
            
        case GCReqOp_BlockOrUnBlock:
            return @"拉黑/解除拉黑";
            
        case GCReqOp_BlockList:
            return @"拉黑用户列表";
            
        case GCReqOp_RemarkUser:
            return @"修改对其他用户的设置（设置备注名，是否展示在亲密列表）";
       
        case GCReqOp_Report: return @"举报";
        case GCReqOp_ReportTypeList: return @"获取举报类型列表";
        case GCReqOp_GetReportList: return @"获取举报中心列表";
        case GCReqOp_GetReportDetail: return @"获取举报详情";

        case GCReqOp_CoinRecord:
            return @"金币收支记录";
        case GCReqOp_Wallet:
            return @"钱包余额信息";

        case GCReqOp_GiveGiftNew:
            return @"送礼（新）";

        case GCReqOp_GlobalConfig:
            return @"获取全局配置";

        case GCReqOp_ChargeSetting: return @"收费设置";
        case GCReqOp_BeautySetting: return @"美颜设置";
        
        case GCReqOp_PrivateSetting: return @"隐私设置";
        case GCReqOp_CommontSetting: return @"通用设置";
        case GCReqOp_NotiSetting: return @"通知设置";
        case GCReqOp_GetSetting: return @"获取设置信息";            
        case GCReqOp_GetChargeSettingsList: return @"收费设置列表";
            
            
        case GCReqOp_RechargeInfo:
            return @"充值页面信息";
        case GCReqOp_RechargePre:
            return @"充值预下单";
        
        case GCReqOp_MyPage:
            return @"我的页面";
            
        case GCReqOp_PhotoAdd:
            return @"添加照片";
            
        case GCReqOp_PhotoDelete:
            return @"删除照片";
            
        case GCReqOp_PhotoPozDrag:
            return @"拖拽修改照片位置";
            
        case GCReqOp_PhotoList:
            return @"照片列表";
            
        case GCReqOp_RealPhotoList:
            return @"真人照片列表";

            
        case GCReqOp_GetTaskList:
            return @"任务中心";
            
            
        case GCReqOp_PointRecordList:
            return @"积分收益记录";
        
        case GCReqOp_GetWithdrawDetail:
            return @"提现记录详情";

        case GCReqOp_IapVer:
            return @"苹果支付验证";
            
        case GCReqOp_MomentBlockList: return @"获取被屏蔽的动态列表";
        case GCReqOp_SystemMsg: return @"收到系统通知";
        case GCReqOp_GetBannerList: return @"获取banner列表";
        case GCReqop_UserAppeal: return @"用户申诉";
            
        case GCReqop_UserStatusCheck:
            return @"用户封禁状态检测";
            
        case GCReqOp_VersionCheck:
            return @"版本更新检查";
            
        case GCReqOp_HttpJsToken:
            return @"生成http账号使用的token";
            
#pragma mark -app全局配置
        case GCReqOp_AppConfigQuery:
            return @"获取App配置";
        case GCReqOp_AppConfigUpdate:
            return @"更新App配置";
    
#pragma mark -app全局配置
//        case GCReqOp_GetUserOnlineReqV2:
//            return @"查询用户在线状态";

        default:
            return Str(@"未配置OP描述=%zd",option);

    }
}


#pragma mark - 🌺🌺🌺消息类型描述
+ (NSString *)displayMsgType:(GCMessageType)msgType {
    switch (msgType) {
        case GCMessageType_Text: return @"文本消息";
        case GCMessageType_At: return @"@消息";
        case GCMessageType_Image: return @"图片消息";
        case GCMessageType_Video: return @"视频消息";
        case GCMessageType_Voice: return @"语音消息";
        case GCMessageType_Gift: return @"礼物消息";
        case GCMessageType_Reply: return @"回复消息";
        case GCMessageType_System: return @"系统提示消息5";
        case GCMessageType_System1000: return @"小秘书系统消息1000";
        case GCMessageType_Assistant: return @"活动助手消息";
        case GCMessageType_System10000: return @"系统通知消息10000";
        case GCMessageType_System10001: return @"系统通知消息10001";
        case GCMessageType_System10002: return @"系统通知消息10002";
        case GCMessageType_ReceivedIntimacyUpdate: return @"亲密度变化通知";
        case GCMessageType_RtcAudio: return @"语音通话";
        case GCMessageType_RtcVideo: return @"视频通话";
        case GCMessageType_AudioMatch: return @"语音速配";
        case GCMessageType_VideoMatch: return @"视频速配";
        case GCMessageType_NewMatchMsg: return @"收到速配通知";
        case GCMessageType_TerminaMatchMsg: return @"终止速配通知";
        
        case GCMessageType_RtcNotify: return @"音视频异常通知";
        case GCMessageType_MineLookMe: return @"谁看过我红点通知";
        
        case GCMessageType_OnlineBulletin: return @"系统在线通告";
        default: return @"无法识别的消息类型";
    }
}


@end
