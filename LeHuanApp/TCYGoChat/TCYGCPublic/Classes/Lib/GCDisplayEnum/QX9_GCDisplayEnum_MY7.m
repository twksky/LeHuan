//
//  GCDisplayEnum.m
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//

#import "QX9_GCDisplayEnum_MY7.h"
#import "GCMessage.h"

@implementation QX9_GCDisplayEnum_MY7

#pragma mark - 🌺🌺🌺消息描述
+ (NSString *)displayRoomMsg:(GCMessage *)msg {
    switch (msg.msgType) {
        case GCMessageType_Text: return @"文本消息";
        case GCMessageType_Gift: return @"礼物消息";
            
        default: {
            switch (msg.contentType) {

                case GCSystemContentType_Room_Joined: return @"加入房间";
                case GCSystemContentType_Room_Share: return @"分享房间";
                case GCSystemContentType_Room_InfoUpdate: {
                    GCRoomMessageContent *content = msg.content;
                    if (content.infoType == GCRoomInfoTypeAnnouncement) return @"房间公告更新";
                    if (content.infoType == GCRoomInfoTypeName) return @"房间名称更新";
                    if (content.infoType == GCRoomInfoTypeBackgroundImageId) return @"房间背景更新";
                    if (content.infoType == GCRoomInfoTypePermission) return @"房间权限更新";
                    if (content.infoType == GCRoomInfoTypeOnMicFree) return @"自由上麦限制更新";
                    if (content.infoType == GCRoomInfoTypeMode) return @"房间模式更新";
                    return @"无法识别的房间信息变更";
                }
                case GCSystemContentType_Room_SystemTip: return @"官方提示消息";
                case GCSystemContentType_Room_Offline: return @"用户掉线";
                case GCSystemContentType_Room_Online: return @"用户掉线重连";
                case GCSystemContentType_Room_Leave: return @"离开房间";
                case GCSystemContentType_Room_RemoveMember: return @"踢出房间";
                case GCSystemContentType_Room_OwnerChange: return @"房主变化";
                case GCSystemContentType_Room_OnMic: return @"上麦";
                case GCSystemContentType_Room_OffMic: return @"下麦";
                case GCSystemContentType_Room_SuspendedLeaveMic: return @"暂离麦位";
                case GCSystemContentType_Room_BackMic: return @"回到麦位";
                case GCSystemContentType_Room_OnMicRequest: return @"收到麦位申请通知";
                case GCSystemContentType_Room_OnMicRequestOperation: return @"收到麦位申请处理通知";
                case GCSystemContentType_Room_MicMute: return @"麦位静音";
                case GCSystemContentType_Room_MicUnmute: return @"麦位取消静音";
                case GCSystemContentType_Room_MicLock: return @"麦位上锁";
                case GCSystemContentType_Room_MicUnlock: return @"麦位解锁";
                case GCSystemContentType_Room_MicSwitch: return @"麦位移动";
                case GCSystemContentType_Room_OnMicInvitation: return @"上麦邀请";
                case GCSystemContentType_Room_Close: return @"房间关闭";
                case GCSystemContentType_Room_TopThree: return @"送礼榜前三变化";
                case GCSystemContentType_Room_HotUpdate: return @"房间热度更新";
                case GCSystemContentType_Room_HotClear: return @"清空房间热度";
                case GCSystemContentType_Room_TV: return @"电视墙消息";
                case GCSystemContentType_Room_RejectBeGuest: return @"拒绝嘉宾位邀请";
                case GCSystemContentType_Room_AddManager: return @"娱乐房-添加管理员";
                case GCSystemContentType_Room_RemManager: return @"娱乐房-移除管理员";
                case GCSystemContentType_AuctionRoom_progressChange:return @"拍拍房流程变化";
                case GCSystemContentType_AuctionRoom_Bid:return @"拍拍房出价";
                    
                case GCSystemContentType_MatchMakingRoom_progressChange:return @"相亲房流程变化";
                case GCSystemContentType_MatchMakingRoom_selectUser: return @"相亲房选择心动用户";
                case GCSystemContentType_Room_UnmatchedAnimation: return @"相亲房配对失败动画";
                default: return @"无法识别消息";
            }
        }
            break;
    }
}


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
        case GCReqOp_UpdateLocation: return @"更新定位";
        case GCReqOp_UpdateInfo: return @"修改用户资料";
            
#pragma mark - 消息
        case GCReqOp_SendMsg: return @"发送单聊消息";
        case GCReqOp_SendGroupMsg: return @"发送群聊消息";
        case GCReqOp_ReceivedMsg: return @"收到消息";
        case GCReqOp_MarkMsgAsRead: return @"标记消息已读";
        case GCReqOp_RecallMessage:  return @"撤回消息";
        case GCReqOp_GetOfflineConversations: return @"获取离线会话列表";
        case GCReqOp_GetChatHistory: return @"获取单聊历史消息";
        case GCReqOp_GetSystemHistory: return @"获取系统通知历史消息";
        case GCReqOp_GetGroupHistory: return @"获取群聊历史消息";
        case GCReqOp_SendFamilyTopMsg: return @"发送群组置顶消息";
        case GCReqOp_GetFamilyTopMsg: return @"获取群组置顶消息";
        case GCReqOp_IceBreakList: return @"破冰列表";
        case GCReqOp_AssistanMessageList: return @"活动助手列表";
            //        case GCReqOp_CreateGroup: return @"创建群组";
            //        case GCReqOp_DissolveGroup: return @"解散群组";
            //        case GCReqOp_GroupList:return @"获取群列表";
            //        case GCReqOp_GetGroupConversations: return @"获取群会话列表";
            //        case GCReqOp_GroupMemberList: return @"获取群成员列表";
            //        case GCReqOp_ModifyGroupInfo: return @"修改群信息(群名/公告/ext ...)";
            //        case GCReqOp_GroupMute: return @"禁言/取消禁言";
            //        case GCReqOp_JoinGroup: return @"进群";
            //        case GCReqOp_LeaveGroup: return @"退群";
            //        case GCReqOp_RemoveGroupMember: return @"移除成员";
            //        case GCReqOp_AddGroupMember: return @"添加成员";
            //        case GCReqOp_GetGroupInfo: return @"群信息";
            //        case GCReqOp_GroupOwnerTransfer: return @"转让群主";
            //        case GCReqOp_SetNtyState: return @"群消息提醒（免打扰）";
            //        case GCReqOp_SetGroupAdmin: return @"设置管理员";
            
#pragma mark - 首页
        case GCReqOp_GetHomeList: return @"获取首页推荐、附件列表";
        case GCReqOp_GetHomeFilterIndexSearch: return @"首页搜索条件";
        case GCReqOp_SetHomeFilterIndexSearch: return @"首页搜索条件更改";
        case GCReqOp_TVAnimationResource: return @"电视墙json资源";
        case GCReqOp_FateGetSwitchStatus: return @"获取缘分开关状态";
        case GCReqOp_FateRecommendSwitch: return @"设置缘分推荐开关";
//        case GCReqOp_FateRecommendQuery: return @"获取缘分推荐"; //不要了
            
#pragma mark - 我的
        case GCReqOp_AccountExist: return @"账号是否存在";
        case GCReqOp_VoiceSignStatus: return @"获取语音签名状态";
        case GCReqOp_VoiceSignText: return @"获取语音签名文本";
        case GCReqOp_VoiceSignUpload: return @"上传语音签名";
        case GCReqOp_GetAuthUserToken: return @"获取实名认证token";
        case GCReqOp_GetAuthUserResult: return @"获取实名认证结果";
        case GCReqOp_AuthUserFaceCheck: return @"头像与人脸比对";
        case GCReqOp_AuthAliyunDeviceToken: return @"检查阿里云设备指纹是否一致";
        case GCReqOp_UpdateAliyunDeviceToken: return @"更新阿里云设备指纹";
        case GCReqOp_GetAliyunAuthToken: return @"获取阿里云设备指纹人脸识别token";
        case GCReqOp_VoiceSignPraise: return @"点赞(语音签名)";
        case GCReqOp_VoiceSignIsPraised: return @"是否已点赞(语音签名)";
        case GCReqOp_GetMyAuthList: return @"我的认证列表";
        case GCReqOp_WriteOffAccount: return @"注销账号";
        case GCReqOp_TaskSignIn: return @"签到";
        case GCReqOp_GetTaskSignInList: return @"签到奖励列表";
        case GCReqOp_SetInviteCode: return @"填写邀请码";
        case GCReqOp_GetInviceIncome: return @"获取邀请收益";
        case GCReqOp_UploadLog:return @"上传错误日志";
        case GCReqOp_VipOrderList:return @"获取vip商品列表";
        case GCReqOp_VipOrderPre:return @"vip 预下单";
#pragma mark - Rtc
        case GCReqOp_StartAudioMatch: return @"开始音视频匹配";
        case GCReqOp_EndMatch: return @"停止音视频匹配";
        case GCReqOp_RtcMatchBulletScreen: return @"获取音视频速配弹幕";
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
        case GCReqOp_GetAgoraRoomInfo: return @"获取语聊房声网信息";
        case GCReqOp_SendAudioRoomMsg: return @"发送语聊房消息";
        case GCReqOp_GetAudioRoomHistoryMsg: return @"获取语聊房历史消息";
        case GCReqOp_GetCurrentAudioRoom: return @"获取当前所在语聊房";
        case GCReqOp_GetAudioRoomList: return @"获取语聊房列表";
        case GCReqOp_CreateAudioRoom: return @"创建语聊房";
        case GCReqOp_CloseAudioRoom: return @"关闭语聊房";
        case GCReqOp_UpdateAudioRoomInfo: return @"更新语聊房信息";
        case GCReqOp_JoinAudioRoom: return @"加入语聊房间";
        case GCReqOp_LeaveAudioRoom: return @"离开语聊房间";
        case GCReqOp_AudioRoomRemoveMember: return @"踢出房间";
        case GCReqOp_AudioRoomOpenStatus: return @"语聊状态更新";
        case GCReqOp_AudioRoomTopHot: return @"顶部展示语聊房";
        case GCReqOp_ClearAudioRoomHot: return @"清空语聊房热度";
        case GCReqOp_OnMic: return @"上麦";
        case GCReqOp_OffMic: return @"下麦";
        case GCReqOp_MuteMic: return @"麦位静音";
        case GCReqOp_UnmuteMic: return @"取消麦位静音";
        case GCReqOp_LockMic: return @"麦位上锁";
        case GCReqOp_UnlockMic: return @"麦位解锁";
        case GCReqOp_SwitchMic: return @"移动麦位";   
        case GCReqOp_GetMicList: return @"获取麦位列表";
        case GCReqOp_InviteMemberOnMic: return @"邀请上麦";
        case GCReqOp_AcceptOnMicInvitation: return @"接受上麦邀请";
        case GCReqOp_AudioRoomRank: return @"语聊房排行榜";
        case GCReqOp_AudioRoomOnline: return @"语聊房在线用户";
        case GCReqOp_AudioRoomTopThreeRank: return @"语聊房送礼榜前三";
        case GCReqOp_AudioRoomUpdateRank: return @"通知服务器更新语聊房送礼前三榜";
        case GCReqOp_AudioRoomExtUserInfo: return @"用户拓展属性 - 粉丝数、关注数、是否搭讪过";
#pragma mark - 娱乐语聊房
        case GCReqOp_AudioPlayRoom_GetAgoraRoomInfo: return @"娱乐语聊房—获取声网信息";
        case GCReqOp_AudioPlayRoom_SendMsg: return @"娱乐语聊房—发送消息";
        case GCReqOp_AudioPlayRoom_GetHistoryMsg: return @"娱乐语聊房—获取历史消息";
        case GCReqOp_AudioPlayRoom_GetRoomInfo: return @"娱乐语聊房—获取房间信息";
        case GCReqOp_AudioPlayRoom_GetRoomList: return @"娱乐语聊房—获取语聊房列表";
        case GCReqOp_AudioPlayRoom_CreateRoom: return @"娱乐语聊房—创建房间";
        case GCReqOp_AudioPlayRoom_UpdateRoomInfo: return @"娱乐语聊房—更新语聊房信息";
        case GCReqOp_AudioPlayRoom_JoinRoom: return @"娱乐语聊房—加入房间";
        case GCReqOp_AudioPlayRoom_LeaveRoom: return @"娱乐语聊房—离开房间";
        case GCReqOp_AudioPlayRoom_ClearHot: return @"娱乐语聊房—清空语聊房热度";
        case GCReqOp_AudioPlayRoom_GetRankList: return @"娱乐语聊房—排行榜单";
        case GCReqOp_AudioPlayRoom_GetOnlineUser: return @"娱乐语聊房—在线用户";
        case GCReqOp_AudioPlayRoom_GetUserInfoExt: return @"娱乐语聊房—用户拓展字段";
        case GCReqOp_AudioPlayRoom_RemoveMember: return @"娱乐语聊房—将用户踢出语聊房";
        case GCReqOp_AudioPlayRoom_TopThreeRank: return @"娱乐语聊房—送礼榜前三";
        case GCReqOp_AudioPlayRoom_UpdateRank: return @"娱乐语聊房—通知服务器更新送礼前三榜";
        case GCReqOp_AudioPlayRoom_OnMic: return @"娱乐语聊房—上麦";
        case GCReqOp_AudioPlayRoom_OffMic: return @"娱乐语聊房—下麦";
        case GCReqOp_AudioPlayRoom_MuteMic: return @"娱乐语聊房—麦位静音";
        case GCReqOp_AudioPlayRoom_UnmuteMic: return @"娱乐语聊房—取消麦位静音";
//        case GCReqOp_AudioPlayRoom_LockMic: return @"娱乐语聊房—麦位上锁";
//        case GCReqOp_AudioPlayRoom_UnlockMic: return @"娱乐语聊房—麦位解锁";
        case GCReqOp_AudioPlayRoom_SwitchMic: return @"娱乐语聊房—移动麦位";
        case GCReqOp_AudioPlayRoom_GetMicList: return @"娱乐语聊房—获取麦位列表";
        case GCReqOp_AudioPlayRoom_InviteMemberOnMic: return @"娱乐语聊房—邀请上麦";
        case GCReqOp_AudioPlayRoom_AcceptOnMicInvitation: return @"娱乐语聊房—接受上麦邀请";
        case GCReqOp_AudioPlayRoom_GetOnMicRequestList: return @"娱乐语聊房—获取麦位申请列表";
        case GCReqOp_AudioPlayRoom_RequestOnMic: return @"娱乐语聊房—申请上麦";
        case GCReqOp_AudioPlayRoom_OperationOnMicRequest: return @"娱乐语聊房—上麦申请操作管理";
        case GCReqOp_AudioPlayRoom_GetAdminList: return @"娱乐语聊房—获取管理员列表";
        case GCReqOp_AudioPlayRoom_OperationAdmin: return @"娱乐语聊房—管理员操作管理";
        case GCReqOp_AudioPlayRoom_GetReserveGiftList: return @"获取拍拍底价礼物表";
        case GCReqOp_AudioPlayRoom_SetReserveGift: return @"设置拍拍底价礼物表";
        case GCReqOp_AudioPlayRoom_AuctionBid: return @"拍拍房-出价";
        case GCReqOp_AudioPlayRoom_AuctionStatusChange: return @"拍拍房-流程变更";
        case GCReqOp_AudioPlayRoom_GetAuctionedRecord: return @"拍拍记录";
        case GCReqOp_AudioPlayRoom_GetMatchMakingLevelInfo: return @"相亲房-获取档位信息";
        case GCReqOp_AudioPlayRoom_UpdateMatchMakingStatus: return @"相亲房-流程变更";
        case GCReqOp_AudioPlayRoom_MatchMakingSelectedUser: return @"相亲房-选择心动用户";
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
            
        case GCReqOp_SendAirdrop: return @"召唤空投";
        case GCReqOp_AirdropReceiveDetail: return @"空投详情";
        case GCReqOp_ReceiveAirDrop: return @"领取空投";
        case GCReqOp_GetUnreceivedAirDrops: return @"获取空投队列";
        case GCReqOp_AirdropList: return @"同步空投列表";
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
        case GCReqOp_RedPacketSend:
            return @"发红包";
        case GCReqOp_RedPacketReceiveInfo:
            return @"红包领取详情";
        case GCReqOp_RedPacketReceive:
            return @"领取红包";
       
        case GCReqOp_Report: return @"举报";
        case GCReqOp_ReportTypeList: return @"获取举报类型列表";
        case GCReqOp_GetReportList: return @"获取举报中心列表";
        case GCReqOp_GetReportDetail: return @"获取举报详情";

        case GCReqOp_CoinRecord:
            return @"金币收支记录";
        case GCReqOp_Wallet:
            return @"钱包余额信息";
        case GCReqOp_Wallet_hefu:
            return @"新钱包余额信息";
        case GCReqOp_GiveGift:
            return @"送礼";
        case GCReqOp_GiveGiftInAudioRoom:
            return @"语聊房送礼";
        case GCReqOp_GiveGiftNew:
            return @"送礼（新）";

        case GCReqOp_GlobalConfig:
            return @"获取全局配置";
            
        case GCReqOp_LoginByOther:
            return @"Token失效";

        case GCReqOp_ChargeSetting: return @"收费设置";
        case GCReqOp_BeautySetting: return @"美颜设置";
        case GCReqOp_NobleSetting: return @"贵族设置";
        case GCReqOp_PrivateSetting: return @"隐私设置";
        case GCReqOp_CommontSetting: return @"通用设置";
        case GCReqOp_NotiSetting: return @"通知设置";
        case GCReqOp_GetSetting: return @"获取设置信息";            
        case GCReqOp_GetChargeSettingsList: return @"收费设置列表";
            
            
        case GCReqOp_RechargeInfo:
            return @"充值页面信息";
        case GCReqOp_RechargePre:
            return @"充值预下单";
            
        case GCReqOp_ChatRoomSameCity:
            return @"同城聊天室列表";
        
        case GCReqOp_ChatSqualAll:
            return @"聊天广场全部";
       
        case GCReqOp_ChatRoomRecentVisit:
            return @"最近访问聊天室列表";
            
        case GCReqOp_ChatRoomFocusOn:
            return @"关注聊天室列表";
            
        case GCReqOp_ChatRoomGov:
            return @"官方聊天室列表";
            
            
        case GCReqOp_CreateFamily:
            return @"创建家族";
            
            
        case GCReqOp_GetFamilyHome:
            return @"家族首页";
            
        case GCReqOp_FamilyFocusOn:
            return @"关注、取消关注";
            
        case GCReqOp_FamilyApply:
            return @"申请加入家族";
            
        case GCReqOp_FamilyExit:
            return @"退出家族";
            
        case GCReqOp_FamilyMemberList:
            return @"家族成员列表";
            
        case GCReqOp_FamilyApplyManager:
            return @"申请处理";
            
        case GCReqOp_FamilyApplyRecord:
            return @"申请记录";
            
        case GCReqOp_FamilyExitRecord:
            return @"退出记录";
            
        case GCReqOp_FamilyRemoveMember:
            return @"移除成员录";
            
        case GCReqOp_FamilyMemberSearch:
            return @"搜索成员";
        case GCReqOp_GetFamilyMember:
            return @"家族成员信息";
        case GCReqOp_FamilySearch:
            return @"搜索家族";
            
        case GCReqOp_FamilyBannedMember:
            return @"禁言家族成员";
            
        case GCReqOp_FamilyMemberRoleSet:
            return @"设置家族成员角色";
            
        case GCReqOp_FamilyVisitChatView:
            return @"进入家族聊天页";
            
        case GCReqOp_FamilyExitChatView:
            return @"离开家族聊天页";
            
        case GCReqOp_GetFamilyList:
            return @"获取家族列表";
        case GCReqOp_GetFamilyUpdate:
            return @"家族信息修改";
        case GCReqOp_MyFamilyInfo:
            return @"我的家族";
            
        case GCReqOp_CreateFamilyPremission:
            return @"创建家族的权限";
            
        case GCReqOp_GetFamilyPermission:
            return @"家族权限";
            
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
            
        case GCReqOp_FamilySignIn:
            return @"家族签到";
            
        case GCReqOp_PointRecordList:
            return @"积分收益记录";
        
        case GCReqOp_GetWithdrawDetail:
            return @"提现记录详情";

//        case GCReqOp_GetWithdrawList:
//            return @"提现商品";
        case GCReqOp_Wallet_productList:
            return @"提现商品";
            
//        case GCReqOp_SendWithdraw:
//            return @"发起提现";
            
        case GCReqOp_GetFamilyRankList:
            return @"家族成员土豪/魅力排行榜";
        
        case GCReqOp_FamilyJoinRedPack:
            return @"<家族加入红包信息";
        
        case GCReqOp_UpdateFamilyJoinRedPack:
            return @"增加家族红包池金币";
        
        case GCReqOp_AddUpdateFamilyJoinRedPack:
            return @"增加家族红包池金币";
        
        case GCReqOp_ApplyJoinFamily:
            return @"批量申请加入家族";

        case GCReqOp_IapVer:
            return @"苹果支付验证";
        
        case GCReqOp_GetNobleList:
            return @"获取贵族列表";
            
        case GCReqOp_GetNobleOrder:
            return @"获取贵族订单";
            
        case GCReqOp_PayNobleOrder:
            return @"支付Vip订单";
            
        case GCReqOp_GetRecommendFamily:
            return @"推荐家族";
            
        case GCReqOp_HotChatEnergyRecordList:
            return @"能量记录列表";
        
        case GCReqOp_HotChatCompoundConfig:
            return @"热聊能量合成配置";
        
        case GCReqOp_HotChatCompound:
            return @"热聊能量合成请求";
        
        case GCReqOp_HotChatAddGift:
            return @"热聊能量合成添加礼物";
        
        case GCReqOp_HotChatGiftAdded:
            return @"热聊能量合成已添加礼物";
        
        case GCReqOp_HotChatReturnGift:
            return @"热聊能量合成礼物退回到背包";
            
//        case GCReqOp_RtcException:
//            return @"音视频通话异常通知";
            
        case GCReqOp_MomentBlockList: return @"获取被屏蔽的动态列表";
        case GCReqOp_SystemMsg: return @"收到系统通知";
        case GCReqOp_GetBannerList: return @"获取banner列表";
        case GCReqop_UserAppeal: return @"用户申诉";
            
            
        case GCReqop_UserStatusCheck:
            return @"用户封禁状态检测";
            
        case GCReqop_FamilyStatusCheck:
            return @"家族冻结状态检测";
            
        case GCReqOp_VersionCheck:
            return @"版本更新检查";
        
        case GCReqOp_FamilyActivityList:
            return @"家族活动表";
       
        case GCReqOp_FamilyPrestige:
            return @"家族威望等级";
            
        case GCReqOp_HttpJsToken:
            return @"生成http账号使用的token";
    
        case GCReqOp_ShareToken:
            return @"生成分享使用的token";
            
#pragma mark -app全局配置
        case GCReqOp_AppConfigQuery:
            return @"获取App配置";
        case GCReqOp_AppConfigUpdate:
            return @"更新App配置";
    
#pragma mark -app全局配置
        case GCReqOp_GetUserOnlineReqV2:
            return @"查询用户在线状态";

                        

        default:
            return @"未配置OP描述";;

    }
}


#pragma mark - 🌺🌺🌺消息类型描述
+ (NSString *)displayMsgType:(GCMessageType)msgType {
    switch (msgType) {
        case GCMessageType_Text: return @"文本消息";
        case GCMessageType_At: return @"@消息";
        case GCMessageType_Image: return @"图片消息";
        case GCMessageType_Image_fen: return @"阅后即焚图片消息";
        case GCMessageType_wish: return @"心愿单消息";
        case GCMessageType_levelup: return @"亲密度升级";
        case GCMessageType_Video: return @"视频消息";
        case GCMessageType_Voice: return @"语音消息";
        case GCMessageType_Gift: return @"礼物消息";
        case GCMessageType_Reply: return @"回复消息";
        case GCMessageType_Redpacket: return @"红包消息";
        case GCMessageType_QuestionAnswer: return @"问答消息";
        case GCMessageType_System: return @"系统提示消息5";
        case GCMessageType_System1000: return @"小秘书系统消息1000";
        case GCMessageType_Assistant: return @"活动助手消息";
        case GCMessageType_System10000: return @"系统通知消息10000";
        case GCMessageType_System10001: return @"系统通知消息10001";
        case GCMessageType_System10002: return @"系统通知消息10002";
        case GCMessageType_System10003: return @"系统通知消息10003";
        case GCMessageType_ReceivedIntimacyUpdate: return @"亲密度变化通知";
        case GCMessageType_ReceivedBlackListOperation: return @"黑名单操作";
        case GCMessageType_ReceivedRecallMessage: return @"撤回消息通知";
        case GCMessageType_ReceivedMessageRead: return @"已读消息通知";
        case GCMessageType_RtcAudio: return @"语音通话";
        case GCMessageType_RtcVideo: return @"视频通话";
        case GCMessageType_AudioMatch: return @"语音速配";
        case GCMessageType_VideoMatch: return @"视频速配";
        case GCMessageType_NewMatchMsg: return @"收到速配通知";
        case GCMessageType_TerminaMatchMsg: return @"终止速配通知";
        case GCMessageType_AudioEnergy: return @"语音能量通话";
        case GCMessageType_VideoEnergy: return @"视频能量通话";
        case GCMessageType_FamilyInvite: return @"家族邀请";
        case GCMessageType_InviteFriendJoinRoom: return @"家族语聊房邀请";
        case GCMessageType_InviteFriendJoinPlayRoom: return @"娱乐语聊房邀请";
        case GCMessageType_PresentNobel: return @"赠送贵族";
        case GCMessageType_AirDrop: return @"空投";
        case GCMessageType_Moment: return @"动态私信";
        case GCMessageType_MomentNotify: return @"动态红点通知";
        case GCMessageType_RtcNotify: return @"音视频异常通知";
        case GCMessageType_MineLookMe: return @"谁看过我红点通知";
        case GCMessageType_AudioRoom: return @"语聊房消息";
        case GCMessageType_OnlineBulletin: return @"系统在线通告";
        default: return @"无法识别的消息类型";
    }
}


#pragma mark - 🌺🌺🌺Code描述
+ (NSString *)displayCode:(GCResponseCode)code {
    switch (code) {
        case GCResponseCodeSuccess: return @"请求成功";
        case GCResponseCodeFailed: return @"请求失败";
        case GCResponseCodeNeedsLogin: return @"需要登录";
        default:  return @"未知错误";
    }
}




@end
