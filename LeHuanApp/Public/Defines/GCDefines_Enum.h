//
//  GCDefines_Enum.h
//  Pods
//
//  Created by apple on 2022/1/6.
//
//  全局枚举定义文件

#ifndef GCDefines_Enum_h
#define GCDefines_Enum_h

#pragma mark - 通用

/// 接口请求OP
typedef NS_ENUM(NSUInteger, GCReqOp){
    GCReqOp_None = 0,
    GCReqOp_SendVerificationCode = 3, ///< 发送短信验证码
    GCReqOp_LoginAndRegister     = 4, ///< 登录注册
    GCReqOp_Logout               = 5, ///< 退出登录
    GCReqOp_LoginByToken         = 6, ///< Token登录
    GCReqOp_LoginInfo            = 7, ///< 第三方授权登录信息
    GCReqOp_SetPassword          = 8, ///< 设置、修改密码
    GCReqOp_BindPhone            = 9, ///< 绑定修改手机号
    GCReqOp_PerfectInfo          = 10, ///< 注册后的完善资料
    GCReqOp_UpdateInfo           = 11, ///< 修改资料
    
    GCReqOp_SendMsg                   = 13, ///< 发送单聊会话消息
    
    GCReqOp_MarkMsgAsRead             = 15, ///< 消息标记为已读
    GCReqOp_RecallMessage             = 16, ///< 撤回单聊消息
    GCReqOp_DeleteMessage             = 17, ///< 删除单聊消息
    ///<
    // 收到80200、80201、80231、80232
    GCReqOp_MessageReceipt           = 19, /// 消息回执

    GCReqOp_LHHHHHHHHHHHHHHHHHHclearOfflineSession = 21, //清空离线会话 参数: 响应:****************************
    GCReqOp_GetOfflineConversations   = 22, ///< 获取离线会话列表
    
    GCReqOp_AccountExist  = 24, ///< 账号是否存在
    GCReqOp_ValidateCode  = 25, ///< 提前验证验证码
    GCReqOp_GetSystemHistory  = 26, ///< 系统通知历史消息
    GCReqOp_LHHHHHHHHHHHHHHHHHHhistoryMessages = 27, // 新版查询历史消息****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHinitMessageList = 30, // 初始化用户消息对象列表****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHreceiveMessageList = 34, // 收到批量消息的op****************************
    
    GCReqOp_VoiceSignStatus    = 40, ///< 语音签名录制状态
    GCReqOp_VoiceSignText      = 41, ///< 获取语音签名文本
    GCReqOp_VoiceSignUpload    = 42, ///< 录制语音签名
    GCReqOp_GetAuthUserToken   = 43, ///< 实名认证token
    GCReqOp_GetAuthUserResult  = 44, ///< 实名认证结果
    GCReqOp_AuthUserFaceCheck  = 45, ///< 头像与人脸比对
    GCReqOp_VoiceSignPraise    = 46, ///< 点赞(语音签名)
    GCReqOp_VoiceSignIsPraised = 47, ///< 是否已点赞(语音签名)
    GCReqOp_GetMyAuthList      = 48, ///< 我的认证列表
    

    GCReqOp_TaskSignIn        = 52, ///< 签到
    GCReqOp_GetTaskSignInList = 53, ///< 签到奖励列表
    GCReqOp_GetTaskSignInListNew = 54, ///< 10天签到列表
    
    GCReqOp_VisiteMeInfo     = 57, /// 谁看过我
    
    GCReqOp_CancelWriteOffAccount    = 60, ///< 撤销注销账号

    GCReqOp_OssConfig            = 100, ///< oss配置，服务器时间
    GCReqOp_VersionCheck         = 101, ///< 版本更新检查
    GCReqOp_AgoraToken           = 110, ///< 获取声网Token
    GCReqOp_LHHHHHHHHHHHHHHHHHHqueryMissCall = 111, //获取离线通话****************************

    GCReqOp_LHHHHHHHHHHHHHHHHHHinteractiveMsg = 113, // 互动消息****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHmissCall = 114, // 错过的通话****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHreCall = 115, // 回拨更新状态****************************
    
    
    
    GCReqOp_MyPage              = 149,  ///<我的页面
    GCReqOp_GetUserInfo          = 150, ///< 查看用户基本资料
    
    
    GCReqOp_GetUserInfoDetail    = 153, ///< 用户首页信息
    GCReqOp_LikeUser             = 154, ///< 发送心动
    GCReqOp_GetUserInfoMoment    = 155, ///< 用户首页动态,分页拉
    GCReqOp_GiftWall             = 156, ///< 用户礼物墙
    ///<
    GCReqOp_SetHomeFilterAccount = 179, ///< 账号搜索用户
    
    GCReqOp_UserSearch           = 180, /// 用户搜索
    
    
    GCReqOp_GetVisitHistory            = 189, ///< 谁看过我/我看过谁
    
    GCReqOp_GetCloseRelationList = 200, ///< 亲密列表
    GCReqOp_GetFriendList        = 201, ///< 好友列表
    GCReqOp_GetAttentionList     = 202, ///< 关注列表
    GCReqOp_GetFansList          = 203, ///< 粉丝列表
    GCReqOp_PayAttention         = 204, ///< 关注
    GCReqOp_CancelAttention      = 205, ///< 取消关注
    GCReqOp_RemoveFans           = 206, ///< 移除粉丝
    GCReqOp_RemoveIntimacy       = 207, ///< 移出亲密
    


    GCReqOp_BlockOrUnBlock       = 250, ///< 拉黑/解除拉黑
    GCReqOp_BlockList            = 251, ///< 拉黑用户列表
    GCReqOp_RemarkUser           = 252, ///< 修改对其他用户的设置（设置备注名，是否展示在亲密列表）
    GCReqOp_LHHHHHHHHHHHHHHHHHHsetDnd = 253, //设置免打扰 参数:SetDndArg 响应:****************************
    
    GCReqOp_MessageQuestList  = 254,///<消息问答列表
    GCReqOp_IceBreakList      = 255,///<破冰提示语列表
    GCReqOp_GetBannerList     = 256,///<banner列表
    
    
    
    GCReqOp_RtcInfo   = 361, ///< 音视频通话检查，(对方收费，是否免打扰)
   // GCReqOp_RtcStart  = 362, ///< 通话开始（双方都加入房间），用于服务端开始扣费，只需要发起方调用
    // 久久爱 改成363 
    GCReqOp_RtcStart  = 363, ///< 通话开始（双方都加入房间），用于服务端开始扣费，只需要发起方调用
    GCReqOp_RtcEnd    = 364, ///< 通话正常结束，用于服务端结束扣费，只需要发起方调用
    GCReqOp_RtcPing   = 365, ///< 通话心跳
    GCReqOp_RtcCountDown   = 366, ///<  通话界面时间小于60s开始倒计时

    GCReqOp_Report          = 400, ///< 举报
    GCReqOp_ReportTypeList  = 401, ///< 举报类型列表
    GCReqOp_GetReportList   = 402, ///< 获取举报列表
    GCReqOp_GetReportDetail = 403, ///< 获取举报详情

    GCReqOp_RechargeInfo         = 500, ///< 充值页面详情
    GCReqOp_RechargePre          = 501, ///< 充值预下单
    GCReqOp_CoinRecord           = 502, ///< 金币收支记录
    GCReqOp_Wallet               = 503, ///< 钱包余额信息
    GCReqOp_IapVer               = 505, ///< 苹果支付验证
    
    GCReqOp_PointRecordList      = 509, ///< 积分收益记录

    GCReqOp_GetWithdrawDetail    = 511, ///< 提现记录详情
    GCReqOp_WithdrawRecordReq    = 512, ///< 提现记录列表
    GCReqOp_FirstRecharge        = 513, ///< 首充活动
    GCReqOp_GiveGiftNew          = 514, ///< 送礼 新
    ///<根据上次充值记录，下次进行充值默认选择高一阶档位，场景：首充弹窗、快捷充值、充值面板
    //op 513, 500 增加一个字段 default int64  ，默认商品的商品ID

    GCReqOp_GetMyProp            = 515,///< 获取我的道具// 宝箱
    ///<
    GCReqOp_OpenTreasureBox              = 516, ///< 开宝箱
//    GCReqOp_GetMyAllKnapsack     = 517, ///< 全部背包
    GCReqOp_GetMyAllGift         = 518, ///<  所有礼物
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHgrowUpTask = 522, // 新手成长任务列表
    GCReqOp_LHHHHHHHHHHHHHHHHHHsendReward = 523, // 领取奖励
    GCReqOp_LHHHHHHHHHHHHHHHHHHsystemSetting = 524, // 系统权限设置

    GCReqOp_LHHHHHHHHHHHHHHHHHHgetSatisfiedConditionFemale = 525, // 获取满足条件的女用户****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHlike = 526, // 搭讪****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHimmediatelyChat = 527, // 立即聊天****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHmakedate = 528, // 视频专区****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHgetNewGiftPack = 529, // 新人礼包****************************
    
    
    // 充值挽留接口
    GCReqOp_RechargeRetainReply = 530,
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHoperateCommUserMsg = 531, // 操作自定义常用语****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHcommUserMsgList = 532, // 自定义常用语列表****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHiceBreakV2 = 533, // 破冰列表V2****************************
    
  
    ///结束通话返回亲密度和积分
    GCReqOp_EndRtcPointIntimacy = 538,
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHgetMsgPageCard = 540, // 消息页贴片****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHcheckActivity = 541, // 首页活动弹窗****************************
    
    // 用户收益明细
    GCReqOp_UserIncomeStatics = 542,
    
    //今日活跃
    GCReqOp_UserActiveStatics = 543,
    
    GCReqOp_GetUseDecoration = 544, ///< 使用我的装扮
    
    GCReqOp_GetMyAllSecoration = 546  ,///< 获取我的装扮
    
    GCReqOp_PhotoAdd = 600, ///<添加照片
    GCReqOp_PhotoDelete = 601, ///<删除照片
    GCReqOp_PhotoPozDrag = 603, ///<拖拽修改照片位置
    GCReqOp_PhotoList = 604, ///<照片列表
    GCReqOp_RealPhotoList = 605, ///<真人照片列表
        
    GCReqOp_ChargeSetting = 700, ///< 收费设置
    GCReqOp_BeautySetting = 701, ///< 美颜设置
    
    GCReqOp_PrivateSetting = 703, ///< 隐私设置
    GCReqOp_CommontSetting = 704, ///<通用设置
    GCReqOp_NotiSetting = 705, ///<通知设置
    GCReqOp_GetSetting = 706, ///<设置信息
    GCReqOp_GetChargeSettingsList = 707, ///<收费设置列表
    GCReqOp_GetTaskList = 708, ///<任务中心
    ///<
    GCReqOp_LHHHHHHHHHHHHHHHHHHgetBeautyConfig = 720, // 获取相芯美颜配置文件****************************
    
    GCReqOp_GetHomeList = 800, ///< 首页推荐、附近的人
    
    GCReqOp_MatchInfo = 806, ///< 检查音视频速配条件
    
//    GCReqOp_StartAudioMatch = 820, ///< 开始匹配
    GCReqOp_EndMatch = 821, ///< 取消音视频匹配
    
    GCReqOp_AccpetMatch = 822, ///<接受速配
    
    GCReqOp_RejectMatch = 823, /// 拒绝速配
    
    ///< 获取视频速配，推荐用户列表
    
    GCReqOp_VideoMatchList = 824, /// 获取视频速配，推荐用户列表

    GCReqop_UserAppeal      = 850, ///用户申诉
    GCReqop_UserStatusCheck = 851, ///用户封禁状态检测

    GCReqOp_HeartBeat = 888, ///< 心跳
    ///<
    GCReqOp_TouchPage = 890, ///< 触碰调用
    
    GCReqOp_MomentPublish       = 1001, ///< 发布动态
    GCReqOp_MomentDelete        = 1002, ///< 删除动态
    GCReqOp_MomentLike          = 1003, ///< 点赞动态
    GCReqOp_LHHHHHHHHHHHHHHHHHHmomentUndoPraise = 1004, //取消点赞 参数:MomentArg 响应: ****************************
    GCReqOp_MomentAddComment    = 1005, ///< 评论动态
    GCReqOp_MomentDeleteComment = 1006, ///< 删除评论
    GCReqOp_MomentRecommendList = 1010, ///< 推荐动态列表
    GCReqOp_MomentAttentionList = 1011, ///< 关注动态列表
    GCReqOp_MomentPersonalList  = 1012, ///< 个人动态列表
    GCReqOp_MomentCommentList   = 1013, ///< 动态评论列表
    GCReqOp_MomentMessageList   = 1014, ///< 动态消息列表
    GCReqOp_MomentMessageMark   = 1015, ///< 动态消息标记
    GCReqOp_MomentDetail        = 1016, ///< 动态详情
    GCReqOp_MomentSameCityList  = 1017, ///< 同城动态列表
    GCReqOp_MomentLatestList    = 1018, ///< 最新动态列表
    GCReqOp_MomentLikeUserList  = 1019, ///< 点赞动态的用户列表
    GCReqOp_MomentRedDotClear   = 1020, ///< 清除关注列表红点
    GCReqOp_MomentBlockList     = 1021, ///< 被屏蔽的动态列表

    GCReqOp_AccostList           = 1300, ///< 用户自定义搭讪语列表
    GCReqOp_UpdateAccost         = 1301, ///< 增删改 搭讪语
    
    GCReqOp_SetInviteCode        = 1311, ///< 设置邀请码

    GCReqOp_ApplyVideoRecommend   = 1400, ///< 申请视频推荐
    GCReqOp_GetVideoRecommendList = 1401, ///< 获取推荐视频列表
    GCReqOp_GetVideoRecommendUser = 1402, ///< 获取一个视频推荐用户
    GCReqOp_GetVideoRecommendInfo = 1403, ///< 获取个人推荐视频信息
    
    GCReqOp_GetIntimacyInfoList    = 1500, ///< 获取亲密度等级说明信息
    ///<
//    GCReqOp_GetUserOnlineReqV2 = 4501, ///<查询用户在线状态接口（V2）
    
    GCReqOp_LinkSetUserAccount = 4600, ///<设置联系方式
    GCReqOp_LinkGetUserAccount = 4601, ///<获取用户联系方式
    GCReqOp_LinkInviteSetAccount = 4602, ///<邀请用户填写联系方式
    GCReqOp_AgreeSendContactInfo = 4603, ///<同意发送联系方式
    GCReqOp_ApplyContactInfo = 4604, ///<申请联系方式
    ///<
    GCReqOp_GuardAngelGet = 4620, ///获取守护天使积分信息
    ///
    GCReqOp_GetVideoShow = 4700, ///查询视频秀返回
    
    GCReqOp_UpVideoShow = 4701, ///更新视频秀请求结构
    ///
    GCReqOp_GetVideoList = 4710, ///获取视频流
    ///
    GCReqOp_ChatUpOnceList = 4800, /// 批量搭讪列表
    GCReqOp_ChatUpOnce = 4801,/// 一次性批量搭讪
    
    // 消息页面一件搭讪
    GCReqOp_IMChatUpOnce = 4802,/// 一次性批量搭讪
    GCReqOp_LHHHHHHHHHHHHHHHHHHChatUpOnceLimitV2 = 4803, // 一次性批量搭讪请求 v2****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHChatUpOnceBeenExposure = 4804, // 女被动曝光****************************
    
    GCReqOp_AppConfigQuery = 4900, ///< // 获取App配置（美颜参数保存）
    GCReqOp_AppConfigUpdate = 4901, ///< // // 更新App配置
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHtaskNotify = 6100, // 任务消息推送****************************

    GCReqOp_LHHHHHHHHHHHHHHHHHHhttpSyncGift = 7000, //同步礼物信息(GET-/gift/sync) 参数:SyncGiftArg 响应:SyncGiftReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhttpGiftList = 7001, // 背包礼物列表(GET-/gift/bag) 参数:GiftListByBagArg 响应:GiftListByBagReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhttpTvMessage = 7100, //电视墙(GET-/index/tv) 参数:TvMessageArg 响应:TvMessageReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhttpRank = 7101, //排行榜(GET-/index/rank) 参数:RankArg 响应:RankReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhttpRankTab = 7102, //排行榜标签(GET-/index/rank_tab) 参数: 响应:RankTabList****************************
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHhelpIndex = 7200, //帮助反馈首页(GET-/help/index) 参数: 响应:QAIndex****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhelpSearch = 7201, //搜索帮助反馈(GET-/help/search) 参数:QASearchArg 响应:QASearchReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhelpOss = 7202, //搜索帮助OSS配置(GET-/help/oss) 参数: 响应:QAOssConfig****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhelpByType = 7203, //获取某个分类的(GET-/help/byType) 参数:QAListByTypeArg 响应:QAListByTypeReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHhelpComplain = 7204, //投诉建议(POST-/help/complain) 参数:ComplainArg 响应:****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHagreement = 7205, // 各种协议(GET-/index/agreement) 参数:AgreementArg 响应:AgreementReply****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHshare = 7206, // 分享页面信息(GET-/share/info) 参数:H5ShareArg 响应:H5ShareReply****************************
    
    
    GCReqOp_GiftSync     = 5000, ///< 全局礼物数据同步
    GCReqOp_GlobalConfig = 5010, ///< 通用全局配置
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHcallRewardState = 5100,//****************************
    
    GCReqOp_HttpJsToken  = 6000, ///< 生成http使用的token
    
    GCReqOp_LHHHHHHHHHHHHHHHHHHloginOffline = 99999, // 设备强制下线****************************
    GCReqOp_LHHHHHHHHHHHHHHHHHHsystemWarning = 100000, // 系统警告弹窗****************************


    GCReqOp_SystemMsg   = 200000001, ///< 系统通知

};


/// 错误码
typedef NS_ENUM(NSUInteger, GCResponseCode){
    
    GCResponseCodeNone = 0, ///< 成功
    
    // 服务端Code
    GCResponseCodeSuccess = 200, ///< 成功
    GCResponseCodeFailed  = 400, ///< 失败
    ///<
    GCResponseSystemOnlineMessage = 10000, ///< 系统在线通告
    
    GCResponseLoginByOther = 9999, //
    GCReqOp_break502 = 502, ///< 网络断了
    GCReqOp_timeout408r = 408, ///< 超时
    
    GCResponseOffline = 99999, //
    
    /*！ 本地自定义Code 区间 【80000 - 90000】*/
    GCResponseCodeNetworkUnavailable = 80000,  ///< 网络不可用
    GCResponseCodeServiceUnreachable = 80001,  ///< 服务器不可达，未连接
    GCResponseCodeServerTimeout      = 80002,  ///< 请求超时
    
    GCResponseCodeInvalidConversation = 80100, ///< 无效的会话数据
    GCResponseCodeInvalidMessage      = 80101, ///< 无效的消息数据
    GCResponseCodeInvalidMessageType  = 80102, ///< 无效的消息类型
    GCResponseCodeInvalidUser         = 80103, ///< 无效的用户数据
    GCResponseCodeInvalidAttachment   = 80104, ///< 无效的附件
    GCResponseCodeInvalidOfflineTime  = 80105, ///< 无效的离线时间
    GCResponseCodeInvalidPHAsset      = 80106, ///< 无效的PHAsset

    
    GCResponseCodeDataBaseOperationFailed         = 80200, ///< 数据库操作失败
    GCResponseCodeDataBaseInsertFailedAlreadExist = 80201, ///< 插入数据库失败，已经存在数据
    GCResponseCodeDataBaseInsertDisable           = 80202, ///< 数据库插入失败，数据设定不可插入

    GCResponseCodeAttachmentUploadFailed = 80300, ///< 附件上传失败

    GCResponseCodeAudioNotFound = 80400, ///< 语音本地数据不存在
    GCResponseCodeAudioPrepareFailed = 80401, ///< 语音解码失败
    GCResponseCodeAudioDecodeError = 80402, ///< 语音解码错误
    GCResponseCodeAudioPlayFailed = 80403, ///< 语音播放失败
    ///
    GCResponseCodeStartRtcResultFailed = 80500, ///< 拨打音视频错误，通用错误
    GCResponseCodeStartRtcResultUnknownType = 80501, ///< 拨打音视频错误，无法识别通话类型
    GCResponseCodeStartRtcResultRtcCallBusy = 80502, ///< 音视频正在通话中
    GCResponseCodeStartRtcResultSystemCallBusy = 80503, ///< 系统来电正在通话中
    GCResponseCodeStartRtcResultSwitchOff = 80504, ///< 功能已关闭
    GCResponseCodeStartRtcResultBanned = 80506, ///< 账号被封禁
    GCResponseCodeStartRtcResultBlock = 80507, ///< 拉黑
    GCResponseCodeStartRtcResultMute = 80508, ///< 免打扰
    GCResponseCodeStartRtcResultIntimacyNotEnough = 80509, ///< 亲密度不足
    GCResponseCodeStartRtcResultBalanceNotEnough = 80510, ///< 余额不足
    GCResponseCodeStartRtcResultEnergyNotEnough = 80511, ///< 能量不足
    GCResponseCodeStartRtcResultRemoteOffLine = 80512, ///< 对方不在线
    GCResponseCodeStartRtcResultNoPermission = 80513, ///< 权限问题

    GCResponseCodeStartRtcResultCreateRoomFailed = 80515, ///< 创建房间失败
    GCResponseCodeOperationSendGift  = 81000, ///< 操作回调-去送礼物
    GCResponseCodeOperationTextChat  = 81001, ///< 操作回调-去文字聊
    GCResponseCodeOperationHideAlerter  = 81002, ///< 操作回调-关闭弹窗

    GCResponseCodeError_88001 = 88001, ///< 内部错误88001

    
};

/// Tabbar
typedef NS_ENUM(NSUInteger, GCTabBarItemType) {
    GCTabBarItemTypeNewHome,   ///< 首页
    GCTabBarItemTypeHome,   ///< 首页
    GCTabBarItemTypeMoment, ///< 动态
    GCTabBarItemTypeChat,   ///< 消息
    GCTabBarItemTypeMine,   ///< 我的
    GCTabBarItemTypeInteraction,   ///< 互动交友
};


/// 红点类型
typedef NS_ENUM(NSUInteger, GCBadgeType) {
    GCBadgeTypeNone,   //无
    GCBadgeTypeRedDot, //红点
    GCBadgeTypeNumber, //数字
};

/// 红点各个业务节点
typedef NS_ENUM(NSUInteger, GCUnreadBusinessType) {
    GCUnreadBusinessTypeNone,               //无
    GCUnreadBusinessTypeRoot,               //根节点
    GCUnreadBusinessTypeHome,               //发现tab
    GCUnreadBusinessTypeMoment,             //动态tab
    
    GCUnreadBusinessTypeIM,                 //消息tab
    GCUnreadBusinessTypeMine,               //我的tab
    GCUnreadBusinessTypeOther,              //其他节点，不统计入各个tab
    
    GCUnreadBusinessTypeMomentNotify,       //动态通知
    GCUnreadBusinessTypeMomentAttention,    //动态关注
    
    GCUnreadBusinessTypeMineVisitMeAttention,    //我的看过我的
    GCUnreadBusinessTypeIMChat,              //会话列表红点
};

/// 文件类型
typedef NS_ENUM(NSUInteger, GCFileType){
    GCFileTypeFile,         ///< 文件
    GCFileTypeImage,        ///< 图片
    GCFileTypeVideo,        ///< 视频
    GCFileTypeVideoImage,   ///< 视频封面
    GCFileTypeVoice,        ///< 语音
};

/// 本地数据搜索方向
typedef NS_ENUM(NSInteger, GCSearchDirection){
    GCSearchDirectionTimeDown = -1, ///< 向下搜索，参考时间点之前
    GCSearchDirectionTimeUp   = 1, ///< 向上搜索，参考时间点之后
};

/// 视频裁剪方式
typedef NS_ENUM(NSUInteger, GCVideoClipStyle) {
    GCVideoClipStyleScaleAspectFit  = 1, ///< 原视频展示，可能存在留边
    GCVideoClipStyleScaleAspectFill = 2, ///< 正方形填充，填满容器
};

/// 播放器Id
typedef NS_ENUM(NSUInteger, GCPlayerId) {
    GCPlayerId_RtcCall  = 1, ///< 音视频通话的播放器
    GCPlayerId_UserInfoVideoReocommend  = 2, ///< 用户详情视频推荐，视频播放器
};

/// 余额不足，充值弹窗的入口
typedef NS_ENUM(NSUInteger, GCBalanceAlerterEntrance) {
    GCBalanceAlerterEntranceNone, ///< 默认
    GCBalanceAlerterEntranceVideoRecommend, ///< 视频推荐弹窗
    ///<
    
    GCBalanceAlerterEntrance_NotEnough = 979797, ///<视频页面余额不足
};


#pragma mark - 消息相关

/// 消息类型
typedef NS_ENUM(NSUInteger, GCMessageType){
    
    GCMessageType_Text      = 1, ///< 纯文本消息
    GCMessageType_Image     = 2, ///< 图片消息
    GCMessageType_Video     = 3, ///< 视频消息
    GCMessageType_Reply     = 4, ///< 回复消息
    GCMessageType_System    = 5, ///< 系统消息
    
    GCMessageType_Voice     = 7, ///< 语音消息
    GCMessageType_Gift      = 8, ///< 礼物消息
    GCMessageType_GiftNew   = 82, ///< 礼物消息(新)

    GCMessageType_System1000 = 1000 , ///< 小秘书系统消息，当前封禁
    GCMessageType_Assistant  = 1001 , ///< 活动助手
    ///<
    GCMessageType_OnlineBulletin  = 1002 , ///< 系统在线通告

    GCMessageType_ReceivedIntimacyUpdate = 2000, ///< 亲密度变化通知
    
    GCMessageType_MT_SetLinkAccount = 2100, ///< 完善联系帐号
    
    ///<
    GCMessageType_RechargeSuccess = 3000, ///< 充值成功
    
    GCMessageType_RollChat = 4000, ///< 滚动聊天
    
    GCMessageType_System10000 = 10000, ///< 系统通知消息，不展示UI
    ///<
    GCMessageType_System10001 = 10001, ///< 系统通知消息，Rtc call tips消息，显示UI(弹窗样式)
    
    GCMessageType_System10002 = 10002, ///< 亲密度弹窗显示
    
    
    

    /*！ 客户端自定义消息类型 区间 【80000 - 90000) */
    GCMessageType_At          = 80100, ///< At消息
    GCMessageType_RtcAudio    = 80200, ///< 语音通话消息
    GCMessageType_RtcVideo    = 80201, ///< 视频通话消息
    
    GCMessageType_RtcInvite   = 80220, ///< 陪聊用户-邀请音视频通话消息
    
    // 以前的
    //GCMessageType_AudioMatch  = 80202, ///< 语音速配消息
    //GCMessageType_VideoMatch  = 80203, ///< 视频速配消息
    // 新的
    GCMessageType_AudioMatch  = 80231, ///< 语音速配消息
    GCMessageType_VideoMatch  = 80232, ///< 视频速配消息
    
    GCMessageType_NewMatchMsg = 80233, ///< 收到新的速配通知
    GCMessageType_TerminaMatchMsg = 80234, ///<终止通知
    
    
    //GCMessageType_RtcInvite
    GCMessageType_MomentNotify = 90000, ///< 动态相关通知
    GCMessageType_RtcNotify    = 90001, ///< 音视频相关通知
    GCMessageType_MineLookMe   = 90002, ///< 谁看过我
};


/// 提示消息类型 1000 + 为自己客户端定的type
typedef NS_ENUM(NSUInteger, GCSystemContentType){
    GCSystemContentType_Default = 0,            ///< 通用提示消息，展示纯文本，没有业务逻辑
    GCSystemContentType_Service = 1,            ///< 后端发送-位置不可变

    GCSystemContentType_CoinBack = 3,           ///<发送金币消息提示 - 位置不可变
    GCSystemContentType_CoinReceiv = 4,         ///<接收金币消息提示 - 位置不可变

//    GCSystemContentType_HeartBeat = 10,         ///<心动消息 - 位置不可变
    
    GCSystemContentType_VideoRecommendAgree = 21,        ///<视频推荐申请同意
    GCSystemContentType_VideoRecommendReject = 22,        ///<视频推荐申请拒绝
    GCSystemContentType_RtcAlertTips =  23,         /// 通话提示在消息页面展示
    
    // 男性弹窗
    GCSystemContentType_IntimacyAlertSendGift = 24,  /// 赠送礼物
    GCSystemContentType_IntimacyAlertChat = 25, ///< 聊天
    GCSystemContentType_IntimacyAlertVideo = 26, ///< 视频
    GCSystemContentType_IntimacyAlertVoice = 27, ///< 语音
    GCSystemContentType_IntimacyAlertFreeChat = 28, ///< 无限聊天
    GCSystemContentType_IntimacyAlertFreeVideo = 29, ///< 无限视频
    GCSystemContentType_IntimacyAlertFreeVoice = 30, ///< 无限语音
    
    GCSystemContentType_IntimacyAlertChangeIntimacy = 31, ///<亲密度变化

    GCSystemContentType_IntimacyAlertFemalIntimacy = 33, /// 女性弹窗
    
    
    GCSystemContentType_ReachedIntimacyLevelAlert = 34, /// 达到亲密度等级
    ///
    GCSystemContentType_FemaleReachedIntimacyLevelAlert = 35, /// 女性达到亲密度等级
    ///
    
    ///女性用户主动搭讪亲密度等级低于X的男性用户，系统自动给男用户发送女性用户的动态卡片
    GCSystemContentType_MomentCardInfo = 36, /// 动态卡片消息
    
    ///当女性用户更新动态成功后，系统自动给和该女性用户亲密度等级大于X发送动态卡片，消息列表外显展示“我更新了一条动态，快来看看吧”
    
    GCSystemContentType_MomentCardInfo_DisplayList = 37, /// 动态卡片消息
    
    GCSystemContentType_ActivityGlobalNotice = 9000, ///< 活动飘屏通知
    GCSystemContentType_AccountBanned = 10000, ///< 收到被封禁
    GCSystemContentType_MsgReviewApprove = 10100, ///< 消息审核通过通知
    GCSystemContentType_MsgReviewDisapprove = 10101, ///< 消息审核不通过通知，消息违规
    GCSystemContentType_VoiceSignStatusChange = 10102, ///< 语音签名审核状态
    GCSystemContentType_TaskComplete = 10103, ///< 任务完成红包弹窗
    GCSystemContentType_ReplyCoinMessageIncomeNotification = 10110, ///< 回复金币消息的收益通知


    GCSystemContentType_MomentMsg = 1, ///< 动态新消息通知
    GCSystemContentType_MomentAttentionRedDot = 2, ///< 动态关注小红点通知

    ///
    GCSystemContentType_MatchSuccess = 1, ///< 速配成功
    GCSystemContentType_MatchTimeout = 2, ///< 速配超时


    /*！ 房间消息 【70000 - 80000) */
    
    GCSystemContentType_RiskViolation = 9001,///< 包含色情、涉政敏感人物、暴恐、违禁等违规信息
    GCSystemContentType_RiskCivilized = 9002,///< 包含不文明用语、灌水信息等
    GCSystemContentType_ADVERTISE = 9003,///< 留外部联系方式、引流、广告等

};

/// 提示消息跳转类型
typedef NS_ENUM(NSUInteger, GCSystemContentLinkType){
    
    GCSystemContentLinkType_None = 0,       ///< 无
    GCSystemContentLinkType_User,           ///< 跳转到用户详情
    GCSystemContentLinkType_UploadPhoto,    ///<跳转至我的相册添加界面
    GCSystemContentLinkType_VoiceSign,      ///<跳转至语音签名录制界面
    
    
    GCSystemContentLinkType_Recharge,       ///<跳转至充值界面
    GCSystemContentLinkType_Certification,  ///<跳转至真人认证界面
    
    GCSystemContentLinkType_Income = 10,         ///<跳转至我的收益界面

    GCSystemContentLinkType_IntegralList,   ///<点击后，女的 积分清单， 男的金币清单
    
    GCSystemContentLinkType_SendGift = 15,       ///<送礼物
    GCSystemContentLinkType_Appeal,         ///<去申诉
    GCSystemContentLinkType_Signin,        ///<点击签到
    GCSystemContentLinkType_Greet,          ///<点击欢迎后，发出一条文本消息，文本内容为“对方昵称欢迎欢迎！”
    
    GCSystemContentLinkType_ToChat = 20,      ///< 立即回复消息-跳转到对方聊天
    GCSystemContentLinkType_ToHome = 21,      ///< 跳首页
    GCSystemContentLinkType_ToVideoPair = 22,      ///<  跳转视频速配
    GCSystemContentLinkType_ToVoicePair = 23,      ///<跳转语音速配
    GCSystemContentLinkType_ToCompleteDetail = 24,      ///< 完善资料
    GCSystemContentLinkType_IncomeSetting = 25,      ///< 收费设置
    GCSystemContentLinkType_MyMomentList = 26,      ///< 我的动态列表
    GCSystemContentLinkType_MomentList = 27,      ///< TA的动态列表
    GCSystemContentLinkType_SelfIntro = 28,      ///< 自我介绍编辑
    GCSystemContentLinkType_HowWrite = 29,      ///< 查看别人怎么写，触击后跳转至看看别人怎么写界面。
    GCSystemContentLinkType_InviteFriend = 30,      ///< 邀请好友
    
    GCSystemContentLinkType_ToUserDetailAndVoiceRtc = 34, ///< 跳转至对应的用户详情并发起语音通话
    GCSystemContentLinkType_Copy = 35, ///<  复制高亮文案
    
    GCSystemContentLinkType_FraudGuidelines = 38,// 防诈骗指南
    
    
    GCSystemContentLinkType_LinkTypeGift = 42 , // 礼物 ，不跳转（不处理）
    GCSystemContentLinkType_LinkTypeProp = 43, //宝箱 、道具
    
    
    GCSystemContentLinkType_SetAccostText = 44, ////去设置搭讪语
    
    GCSystemContentLinkType_SetVideoShow = 45, /// 去设置视频秀
    GCSystemContentLinkType_SetBeauty = 46, /// 去设置美颜
    GCSystemContentLinkType_SetPermissions = 47, /// 去设置权限
    
    GCSystemContentLinkType_GoIMHome = 48, /// 去聊天首页
    
    GCSystemContentLinkType_GoAppHome = 49, /// 去app首页

    
    GCSystemContentLinkType_GoCustomerService = 51, /// 客服
    ///
    GCSystemContentLinkType_UserManagementSpecial = 52, /// 用户管理规范
    
    ///本地
    GCSystemContentLinkType_Recall = 1000,          ///<撤回消息
};


/// 会话类型
typedef NS_ENUM(NSUInteger, GCConversationType){
    GCConversationTypeChat      = 1, ///< 单聊会话
    GCConversationTypeSystem  = 100, ///< 系统离线通知
};

/// 消息发送状态
typedef NS_ENUM(NSUInteger, GCMessageStatus){
    GCMessageStatusNone,     ///< 初始状态
    GCMessageStatusLoading,  ///< 发送中/加载中
    GCMessageStatusSuccess,  ///< 发送/加载成功
    GCMessageStatusFailed,   ///< 发送/加载失败
    GCMessageStatusForbid,   ///< 发送/加载失败,禁止重发
};

/// 消息审核状态
typedef NS_ENUM(NSUInteger, GCMessageReviewStatus){
    GCMessageReviewStatusNone,        ///< 初始状态/不需要审核
    GCMessageReviewStatusReviewing,   ///< 审核中
    GCMessageReviewStatusApproved,    ///< 审核通过
    GCMessageReviewStatusDisapproved, ///< 审核不通过
};

/// 消息金币状态
typedef NS_ENUM(NSUInteger, GCMessageCoinStatus){
    GCMessageCoinStatusNone,       ///< 非金币消息
    GCMessageCoinStatusUnreceived, ///< 金币未领取
    GCMessageCoinStatusReceived,   ///< 金币已领取
};

typedef NS_ENUM(NSUInteger, GCMessageSource) {
    GCMessageSource_None,
    
    GCMessageSource_Accost, ///<搭讪消息
    GCMessageSource_Comm, ///<常用语消息
    GCMessageSource_IceBreaker, ///<破冰消息

};

#pragma mark - 活动助手相关

///公告类型
typedef NS_ENUM(NSUInteger, GCAssistantType) {
    GCAssistantTypeNormal   = 1, ///< 普通公告
    GCAssistantTypeActivity = 2, ///< 活动公告
};

///公告跳转类型
typedef NS_ENUM(NSUInteger, GCAssistantLinkType) {
    GCAssistantLinkTypeNative = 1,    ///< 原生
    GCAssistantLinkTypeH5,              ///< H5
    GCAssistantLinkTypeCustom,          ///< 自定义界面
    GCAssistantLinkTypeProtocol,        ///< 协议
};

typedef NS_ENUM(NSUInteger, GCAssistantStatus) {
    GCAssistantStatus_Sended = 2,///< 已发送
    GCAssistantStatus_Recall = 3,///<已召回
};

#pragma mark - 音视频相关
/*!
 * @enum  GCCallType
 * @brief 通话类型
 *
 * @discussion
 * 1.语音通话 2.视频通话 3.语音速配 
 */
typedef NS_ENUM(NSUInteger, GCCallType) {
    GCCallTypeNone       = 0, ///< 没有在通话
    GCCallTypeAudio      = 1, ///< 语音通话
    GCCallTypeVideo      = 2, ///< 视频通话
    GCCallTypeAudioMatch = 3, ///< 语音速配
    GCCallTypeVideoMatch = 4, ///< 视频速配

    GCCallTypeVideoRecommend = 20, ///< 视频推荐通话
};

/*!
 * @enum  GCCallStatus
 * @brief 通话状态
 */
typedef NS_ENUM(NSUInteger, GCCallStatus) {
    GCCallStatusDefault,      ///< 默认，闲置状态
    GCCallStatusDialing,      ///< 拨号中，（呼叫方发起通话 - 收到邀请回执）
    GCCallStatusInviting,     ///< 邀请中，（收到邀请或邀请回执 - 用户同意接听）
    GCCallStatusConnecting,   ///< 连接中，（用户同意接听 - 双方都成功加入房间）
    GCCallStatusCalling,      ///< 通话中
    GCCallStatusFinished,     ///< 通话结束
};

/*!
 * @enum  GCRtcMatchStatus
 * @brief 音视频速配状态
 */
typedef NS_ENUM(NSUInteger, GCRtcMatchStatus) {
    GCRtcMatchStatusNone, ///< 默认，不在匹配中
    GCRtcMatchStatusMatching, ///< 速配页面匹配中
    GCRtcMatchStatusBackgroundMatching, ///< 后台匹配中
    GCRtcMatchStatusSuccess, ///< 匹配成功
};

/*!
 * @enum  GCRtcEventType
 * @brief 事件类型
 *
 * @discussion
 * 0.发起通话邀请 1.收到邀请发送回执 2.接听 3.成功加入房间 100.挂断 101.通话失败 102.取消通话 103.拒绝 104.忙线 105.超时无应答 106.功能版本不支持 107.通话异常中断
 */
typedef NS_ENUM(NSUInteger, GCRtcEvent) {
    GCRtcEventInvite         = 0, ///< 发起通话邀请
    GCRtcEventResponseInvite = 1, ///< 收到邀请，发送回执
    GCRtcEventAnswer         = 2, ///< 接听
    GCRtcEventJoinedRoom     = 3, ///< 成功加入房间
    GCRtcEventCameraStatus   = 4, ///< 对方加入房间后，告诉对方自己的摄像头状态
    GCRtcEventHangup       = 100, ///< 挂断
    GCRtcEventFailed       = 101, ///< 通话失败，无网络、加入房间失败等原因
    GCRtcEventCancel       = 102, ///< 取消通话
    GCRtcEventReject       = 103, ///< 拒绝
    GCRtcEventBusy         = 104, ///< 忙线
    GCRtcEventNoResponse   = 105, ///< 超时无应答
    GCRtcEventUnsupported  = 106, ///< 功能/版本 不支持
    GCRtcEventException    = 107, ///< 通话异常中断
    GCRtcEventDeductFailed = 108, ///< 扣费失败
    GCRtcEventArrearages   = 201, ///< 服务端推送-余额不足
    GCRtcEventIllegally    = 202, ///< 服务端推送-违规
    GCRtcEventEndByService = 203, ///< 服务端推送-正常通话结束
    GCRtcEventIllegallyTip = 205, ///< 服务端推送-违规提示，超过次数后违规挂断

    //GCRtcEventYellowCode = 100,   ///<
};


typedef NS_ENUM(NSUInteger, GCRtcEventCode) {
    

    GCRtcEventCodeYellow = 100,   ///< 涉黄
};



typedef NS_ENUM(NSUInteger, GCRtcEventKind) {
    

    GCRtcEventKind_FreeCoin = 1,   ///< 免费金币不足
};


// 需要和后端同步
typedef NS_ENUM(NSUInteger, GCRtcKindBlackScreen) {
    

    GCRtcKindBlackScreen_Video = 1,   ///< 视频黑屏
    GCRtcKindBlackScreen_Audio = 2,   ///< 音频黑屏
    ///<
    GCRtcKindBlackScreen_All = 3,  ///< 视频和音频都关闭
};


/*!
 * @enum  GCRtcEntrance
 * @brief 音视频通话入口
 *
 * @discussion
 * 0.收到通话邀请 1.点击音视频消息Cell发起通话 2.点击ChatBar发起通话
 */
typedef NS_ENUM(NSUInteger, GCRtcEntrance) {
    
    // 和安卓保持一致
    GCRtcEntranceUnknown    = 0, ///< 未知入口/收到通话邀请
    GCRtcEntranceCell       = 1, ///< 点击音视频消息Cell发起通话
    GCRtcEntranceChatBar    = 2, ///< 点击ChatBar发起通话
    GCRtcEntranceEnergy     = 3, ///< 点击能量拨打音视频电话
    GCRtcEntranceTips       = 4, ///< 小助手tips点击
    GCRtcEntranceInvitation = 5, ///< 通过邀请消息拨打
    GCRtcEntranceAudioMatch = 6, ///< 语音速配入口
    GCRtcEntranceVideoMatch = 7, ///< 视频速配入口
    GCRtcEntranceUserInfoVideo = 8, ///< 点击用户详情的视频按钮 ，个人资料页
    GCRtcEntranceVideoRecommend = 9, ///< 视频推荐弹窗
    
    GCRtcEntranceVideoRecommendSecretly = 10, ///< 视频推荐偷偷看我
    ///<
    GCRtcEntranceAppMainHome = 11, ///< app首页
    
    GCRtcEntranceVideoListShow = 12, ///< 从视频秀点击进入

    ///<
    
    
    GCRtcEntranceDate = 13, ///< 约会拨打
    ///<
    GCRtcEntranceAutoCallAlert = 14, /// 自动拨打弹框提示
    ///<
    ///<
    
    
    
  
    
   // GCRtcEntranceMatchFakeCall = 9999,    ///< 通过视频速配弹出假的接听通话界面

    //GCRtcEntranceVideoRecommend
   // GCRtcEntranceVideoRecommend_NotEnough = 99999, ///< 主动发起视频通话余额不足
};


// app本地自定义进入类型
typedef NS_ENUM(NSUInteger, GCAppNativeRtcEntrance){
    
    GCAppNativeRtcEntranceMatchFakeCall = 9999,    ///< 通过视频速配弹出假的接听通话界面

    //GCRtcEntranceVideoRecommend
    GCAppNativeRtcEntranceVideoRecommend_NotEnough = 99999, ///< 主动发起视频通话余额不足
};

#pragma mark - 短信验证码类型
typedef NS_ENUM(NSUInteger, GCVerificationCodeType) {
    GCVerificationCodeTypeLoginAndRegister = 0, ///< 登录注册
    GCVerificationCodeTypeSetPassword      = 1, ///< 设置、重置密码
    GCVerificationCodeTypeDestroyAccount   = 2, ///< 注销账号
    GCVerificationCodeTypeBindPhone        = 3, ///< 绑定、修改手机号
};


#pragma mark - 用户相关

/// 性别
typedef NS_ENUM(NSUInteger, GCGenderType) {
    GCGenderTypeUnknown = 0,  ///< 未知
    GCGenderTypeMale    = 1,  ///< 男性
    GCGenderTypeFemale  = 11, ///< 女性
};

/// 账号状态
typedef NS_ENUM(NSUInteger, GCAccountStatus) {
    GCAccountStatusNone,
    GCAccountStatusActive = 1,///<正常可用
    GCAccountStatusActiveAllBan = 11, ///< 全部封禁
    GCAccountStatusActivePartBan = 12, ///< 部分封禁

};

/// 账号状态
typedef NS_ENUM(NSUInteger, GCAccountRiskStatus) {
    GCAccountRiskStatusNone,
    GCAccountRiskStatusNormal,
};

/// 账号状态
typedef NS_ENUM(NSUInteger, GCAccountMuteStatus) {
    GCAccountMuteStatusNone,
    GCAccountMuteStatusNormal,
};
/// 账号状态（注销）
typedef NS_ENUM(NSUInteger, GCAccountRevokedStatus) {
    GCAccountRevokedStatusNone,
    GCAccountRevokedStatusNormal = 1,// 正常
    GCAccountRevokedStatusRevoking = 2,// 注销中
    GCAccountRevokedStatusRevoked = 3,// 已注销
};

/// 情感状态
typedef NS_ENUM(NSUInteger, GCEmotionStatus) {
    GCEmotionStatusNone    = 0, ///< 未知
    GCEmotionStatusSingle  = 1, ///< 单身
    GCEmotionStatusInLove  = 2, ///< 恋爱中
    GCEmotionStatusDivorce = 3, ///< 离异
    GCEmotionStatusWidowed = 4, ///< 丧偶
    GCEmotionStatusMarried = 5, ///< 已婚
    GCEmotionStatusSecret  = 6, ///< 保密
};

/// 学历
typedef NS_ENUM(NSUInteger, GCEducationType) {
    GCEducationTypeNone          = 0, ///< 无
    GCEducationTypeJunior        = 1, ///< 初中
    GCEducationTypeTechnical     = 2, ///< 中专
    GCEducationTypeHigh          = 3, ///< 高中
    GCEducationTypeCollege       = 4, ///< 大专
    GCEducationTypeUndergraduate = 5, ///< 本科
    GCEducationTypeDoubleMaster  = 6, ///< 双学士
    GCEducationTypeMaster        = 7, ///< 硕士
    GCEducationTypeDoctor        = 8, ///< 博士
};

/// 收入等级
typedef NS_ENUM(NSUInteger, GCIncomeLevel) {
    GCIncomeLevel_None         = 0, ///< 无
    GCIncomeLevel_Five         = 1, ///< 5万以下
    GCIncomeLevel_Ten          = 2, ///< 5万~10万
    GCIncomeLevel_Twenty       = 3, ///< 10万~20万
    GCIncomeLevel_Thirty       = 4, ///< 20万~30万
    GCIncomeLevel_Fifty        = 5, ///< 30万~50万
    GCIncomeLevel_Hundred      = 6, ///< 50万~100万
    GCIncomeLevel_HundredAbove = 7, ///< 100万以上
};

/// 住房情况
typedef NS_ENUM(NSUInteger, GCHousingType) {
    GCHousingType_None        = 0, ///< 无
    GCHousingType_SelfMine    = 1, ///< 住自己的房
    GCHousingType_SelfRent    = 2, ///< 租房自住
    GCHousingType_CoRent      = 3, ///< 与人合租
    GCHousingType_Dormitory   = 4, ///< 住宿舍
    GCHousingType_WithParents = 5, ///< 与父母同住
};

/// 购房情况
typedef NS_ENUM(NSUInteger, GCOwnHouseType) {
    GCOwnHouseType_None        = 0, ///< 无
    GCOwnHouseType_Purchased    = 1, ///< 已购房
    GCOwnHouseType_NoPurchased        = 2, ///< 暂未购房
    GCOwnHouseType_Plan      = 3, ///< 计划购房中
};

/// 购车情况
typedef NS_ENUM(NSUInteger, GCPersonCarType) {
    GCPersonCarType_None                = 0, ///< 无
    GCPersonCarType_PurchasedLuxury     = 1, ///< 已购车（豪华型）
    GCPersonCarType_PurchasedMiddle     = 2, ///< 已购车（中档）
    GCPersonCarType_PurchasedEconomical = 3, ///< 已购车（经济型）
    GCPersonCarType_NoPurchased         = 4, ///< 暂未购车
};
/// 更新用户信息
typedef NS_ENUM(NSUInteger, GCUpdateUserInfoType) {
    GCUpdateUserInfoType_None = 0,// 未设置
    GCUpdateUserInfoType_Avatar = 1,// 用户头像
    GCUpdateUserInfoType_Nickname = 3,// 用户昵称
    GCUpdateUserInfoType_Birthday = 6,// 生日
    GCUpdateUserInfoType_Height = 7,// 身高
    GCUpdateUserInfoType_Emotion = 8,// 情感状态
    GCUpdateUserInfoType_Education = 9,// 学历
    GCUpdateUserInfoType_Income = 10,// 年收入
    GCUpdateUserInfoType_Profession = 11,// 职业
    GCUpdateUserInfoType_Signature = 12,// 个性签名
    GCUpdateUserInfoType_School = 13,// 毕业学校
    GCUpdateUserInfoType_Weight = 14,// 体重
    GCUpdateUserInfoType_Hometown = 15,// 家乡
    GCUpdateUserInfoType_Housing = 16,// 住房情况
    GCUpdateUserInfoType_House = 17,// 购房子
    GCUpdateUserInfoType_Car = 18,// 购车
    GCUpdateUserInfoType_Introduction = 19,// 个人介绍结构
    GCUpdateUserInfoType_Label = 20,// 标签参数格式UserLabel数组结构
    GCUpdateUserInfoType_VoiceSign= 21,// 语音签名
};

typedef NS_ENUM(NSUInteger, GCUserSettingType) {
    GCUserSettingType_None,
    GCUserSettingType_Intimacy, ///<0展示在亲密度列表，1不展示在亲密度列表
    GCUserSettingType_RemarkName,///<备注名
};

///MARK: 申诉
typedef NS_ENUM(NSUInteger, GCAppealType) {
    GCAppealType_None,
    GCAppealType_User, ///<用户申诉
};

typedef NS_ENUM(NSUInteger, GCAppealStatus) {
    GCAppealStatus_None,
    GCAppealStatus_Ing, ///<申诉中
    GCAppealStatus_Fail,///<申诉失败
    GCAppealStatus_Success,///<申诉成功
};



#pragma mark - 登录相关

typedef NS_ENUM(NSUInteger, GCLoginType) {
    GCLoginType_PhoneCode  = 0, ///< 手机验证码登录
    GCLoginType_oauthPhone = 1, ///< 本机号码一键登录
    GCLoginType_Wechat     = 2, ///< wx登录
    GCLoginType_QQ         = 3, ///< QQ登录
    GCLoginType_Apple      = 4, ///< 苹果登录
    GCLoginType_Pwd        = 5, ///< 密码登录
    GCLoginType_ResetPassword        = 6, ///< 重置密码的登录
};

typedef NS_ENUM(NSUInteger, GCBindPhoneType) {
    GCBindPhoneType_None  = 0, ///
    GCBindPhoneType_Local = 1, /// 一键取号
    GCBindPhoneType_Code     = 2, ///验证码
};

typedef NS_ENUM(NSUInteger, GCSetPasswordType) {
    GCSetPasswordType_None  = 0, ///
    GCSetPasswordType_First = 1, /// 设置密码
    GCSetPasswordType_Update     = 2, /// 修改密码
    GCSetPasswordType_Reset     = 3, ///重置
};

typedef NS_ENUM(NSUInteger, GCSMSCodeType) {
    GCSMSCodeType_LoginOrRegister  = 0, ///< 登录注册
    GCSMSCodeType_SetOrResetPwd = 1, ///< 第一次设置密码、重置密码
    GCSMSCodeType_CancelAccount     = 2, ///< 注销账号
    GCSMSCodeType_ChangeOrBindCellPhone         = 3, ///< 绑定或者更换手机号
};

#pragma mark - 其他
/// 拉黑类型
typedef NS_ENUM(NSUInteger, GCBlockType){
    GCBlockNone, ///< 无
    GCBlockUser, ///< 用户
    GCBlockMoment, ///<动态
    
};

#pragma mark - 礼物

//送礼物类型
typedef NS_ENUM(NSUInteger, GCGiveGiftType) {
    GCGiveGiftTypeSingle = 1, //单聊送礼
};

//礼物背包类型
typedef NS_ENUM(NSUInteger, GCGiftType) {
    GCGiftTypeNone,
    GCGiftTypeNormal,       ///<普通
};

//礼物背包类型
typedef NS_ENUM(NSUInteger, GCGiftBagType) {
    GCGiftBagTypeNone,
    GCGiftBagTypeAll,       ///<全部
    
    GCGiftBagTypeChat,      ///<聊天

    GCGiftBagTypeMyBag = 15, ///<背包礼物
};


/// 礼物类型
typedef NS_ENUM(NSUInteger, GCGiftFormatType) {
    GCGiftFormatTypeNone,
    GCGiftFormatTypestatic = 1,  ///<仅静态图
    GCGiftFormatTypeMp4 = 2,     ///<mp4动画
};

/// 礼物状态
typedef NS_ENUM(NSUInteger, GCGiftStatus) {
    GCGiftStatusNone,
    GCGiftStatusNormal = 1,  ///<正常
    GCGiftStatusOff = 2,       ///<下架
};

#pragma mark - 家族

#pragma mark - 设置

///收费设置
typedef NS_ENUM(NSInteger,GCSettingChargeType)
{
    GCSettingChargeTypeNone, ///< 无
    GCSettingChargeTypeMsgCoin, //消息收费
    GCSettingChargeTypeRecVoice, //接受语音
    GCSettingChargeTypeVoiceCoin, //语音价格
    GCSettingChargeTypeRecVideo, //接受视频
    GCSettingChargeTypeVideoCoin, //视频每分钟价格
};

///美颜设置
typedef NS_ENUM(NSInteger,GCSettingBeautyType)
{
    GCSettingBeautyTypeNone, ///< 无
    GCSettingBeautyTypeWhite, //美白
    GCSettingBeautyTypeMicrodermabrasion, //磨皮
    GCSettingBeautyTypeRosy,    //红润
    GCSettingBeautyTypeSharpen, //锐化
};

///隐私设置
typedef NS_ENUM(NSInteger,GCSettingPrivacyType)
{
    GCSettingPrivacyTypeNone, ///< 无
   
};

///通用设置
typedef NS_ENUM(NSInteger,GCSettingCommonType)
{
    GCSettingCommonTypeNone, ///< 无
    
    GCSettingCommonTypeAutoPlay, //自动播放视频
    GCSettingCommonTypeShowIntimacy,    //聊天顶部显示亲密度红心
    GCSettingCommonTypeShowPoint, //聊天顶部显示积分收益
    GCSettingCommonTypeVideoRecommend, //视频推荐
};

///新消息通知设置
typedef NS_ENUM(NSInteger,GCSettingNtyType)
{
    GCSettingNtyTypeNone, ///< 无
    GCSettingNtyTypeNewMsg,  //新消息通知
    GCSettingNtyTypeTopMsg,  //顶部消息通知
    GCSettingNtyTypeMsgDetail, //消息详情
    GCSettingNtyTypeVoice, //声音通知
    GCSettingNtyTypeShake, //震动通知
    GCSettingNtyTypeCoin, //获得金币通知
    GCSettingNtyTypeAudioVideo, //声音、视频通知
   
};

///充值金币方式
typedef NS_ENUM(NSInteger,GCRechargeMethodType)
{
    GCRechargeMethodTypeNone, //无
    GCRechargeMethodTypeIap, //内购
};


typedef NS_OPTIONS(NSUInteger, GCGetSettingType) {

    GCGetSettingTypeCharge    = 1 << 0, //收费设置
    GCGetSettingTypeBeauty  = 1 << 1, //美颜设置
    
    GCGetSettingTypePrivacy  = 1 << 3, //隐私设置
    GCGetSettingTypeCommon  = 1 << 4, //通用设置
    GCGetSettingTypeNoti  = 1 << 5, //消息通知设置
};

/** 语音签名状态 */
typedef NS_ENUM(NSUInteger, GCVoiceSignRecordStatusType) {
    GCVoiceSignRecordStatusTypeNone = 0,// 未曾处理过
    GCVoiceSignRecordStatusTypeNormal = 1,// 正常可录制
    GCVoiceSignRecordStatusTypeReview = 2,// 审核中
    GCVoiceSignRecordStatusTypeReject = 3,// 拒绝录制
    GCVoiceSignRecordStatusTypeSuccess = 10,// 成功
};

/** 语音签名审核状态 */
typedef NS_ENUM(NSUInteger, GCEditVoiceSignStatusType) {
    GCEditVoiceSignStatusTypeNone = 0,// 未曾处理过
    GCEditVoiceSignStatusTypeReview = 1,// 审核中
    GCEditVoiceSignStatusTypeReject = 3,// 拒绝
    GCEditVoiceSignStatusTypeSuccess = 11,// 通过
};
/** 头像审核状态 */
typedef NS_ENUM(NSUInteger, GCEditAvatarStatusType) {
    GCEditAvatarStatusTypeNone = 0,// 未曾处理过
    GCEditAvatarStatusTypeTypeReview = 1,// 审核中
    GCEditAvatarStatusTypeTypeReject = 3,// 拒绝
    GCEditAvatarStatusTypeTypeSuccess = 11,// 通过
};
/** 自我介绍审核状态 */
typedef NS_ENUM(NSUInteger, GCEditIntroduceStatusType) {
    GCEditIntroduceStatusTypeNone = 0,// 未曾处理过
    GCEditIntroduceStatusTypeReview = 1,// 审核中
    GCEditIntroduceStatusTypeReject = 3,// 拒绝
    GCEditIntroduceStatusTypeSuccess = 11,// 通过
};

#pragma mark -- 举报
/// 举报类型
typedef NS_ENUM(NSUInteger, GCReportTargetType) {
    GCReportTargetTypeNone = 0,// 未曾处理过
    GCReportTargetTypeUser = 1,// 用户举报
    GCReportTargetTypeSingleMsg = 2,// 单聊举报
    
    GCReportTargetTypeMoment = 4,// 动态
    GCReportTargetTypeComment = 5,// 动态评论
    
};

/// 举报中心列表类型
typedef NS_ENUM(NSUInteger, GCReportCenterItemType) {
    GCReportCenterItemTypeMine = 1,// 我举报的
    GCReportCenterItemTypeByOthers = 2,// 被人举报
};


// 协议类型 1:关于app 2:用户协议 3:隐私条款 4:用户管理规范 5:充值协议 6:会员开通协议 7:提现协议 8:防诈骗 9:解禁承诺书
typedef NS_ENUM(NSInteger,GCAppProtocalType)
{
    GCAppProtocalTypeAbout = 1, //关于
    GCAppProtocalTypeUserPolicy = 2, //用户协议
    GCAppProtocalTypeSecretPolicy = 3, //隐私协议
};

/// 获取banner运营位的类型
typedef NS_ENUM(NSInteger,GCBannerType) {
    GCBannerType_none   = 0,
    GCBannerType_index  = 1, ///< 首页banner
    
    GCBannerType_task   = 3, ///< 任务页banner
    GCBannerType_qa     = 4, ///< 帮助页banner
    GCBannerType_mine   = 5, ///< 我的页面banner
    GCBannerType_Conversation = 6, ///< 消息会话页面banner
};



#pragma mark - 弹窗相关
/// 弹窗Id定义，用于弹窗去重
typedef NS_ENUM(NSUInteger, GCAlerterId) {
    GCAlerterId_Default, ///< 默认，0，不去重
    GCAlerterId_Banned, ///< 被封禁的弹窗
    GCAlerterId_NeedsLogin, ///< 需要重新登录的弹窗Id
    GCAlerterId_VersionUpdate, ///< 版本更新弹窗
    
    GCAlerterId_BalanceNotEnough, ///< 余额不足弹窗

    GCAlerterId_RoomRtcBusyTip, ///< 正在语聊房进入通话或正在通话进入语聊房的弹窗
    GCAlerterId_RtcIllegallyTip, ///< 音视频违规提示弹窗
    GCAlerterId_RtcIllegallyEnd, ///< 音视频违规挂断弹窗
    GCAlerterId_RecommendVideo, ///< 视频推荐弹窗
    GCAlerterId_SendGift, ///<礼物面板弹窗
    
    GCAlerterId_FirstRechargeAlert, ///< 首充弹窗
    ///<
    GCAlerterId_OneKeyAccostAlert, ///< 一键搭讪弹窗
    ///<
    GCAlerterId_IntimacyLevelAlert, ///<亲密度等级弹窗
  
    GCAlerterId_IntimacyRemindAlert, ///< 亲密度等级提醒弹窗

};

/// 弹窗Id定义，用于弹窗去重
typedef NS_ENUM(NSUInteger, GCAlerterCategory) {
    GCAlerterCategoryNone, ///< 默认
    
};

/// 弹窗优先级定义，优先级越高，展示越靠前（弹窗优先级设置 登录被踢＞封禁＞升级＞定位获取＞签到＞搭讪）
typedef NS_ENUM(NSUInteger, GCAlerterLevel) {
    GCAlerterLevel_Default, ///< 默认优先级，如果有 >= 10000的优先级
    GCAlerterLevel_AuthDevice = 90, ///< 设备指纹认证弹窗（真人认证）
    GCAlerterLevel_ChatUp = 100, ///< 搭讪弹窗
    GCAlerterLevel_SignIn = 200, ///< 签到弹窗
    GCAlerterLevel_SignInReward = 201, ///< 签到奖励弹窗
    GCAlerterLevel_RedAward = 202, ///< 红包奖励弹窗
    GCAlerterLevel_RequestPermission = 8000, ///< 请求权限弹窗
    
    GCAlerterLevel_Teenage = 9998, ///<青少年弹窗
    GCAlerterLevel_VersionUpdate = 9999, ///< 版本更新弹窗，非强更
    GCAlerterLevel_Banned = 10000, ///< 被封禁的弹窗
    GCAlerterLevel_NeedsLogin = 10001, ///< 需要重新登录的弹窗
//    GCAlerterLevel_ForceVersionUpdate = 10002, ///< 版本更新弹窗，强更
    GCAlerterLevel_NoHide = 99999, ///< 不会隐藏的弹窗，用于设置hideLevel
};

/// 视图优先级定义，优先级越高，展示越靠前
typedef NS_ENUM(NSUInteger, GCViewLevel) {
    GCViewLevel_Default, ///< 默认优先级，0
    
    GCViewLevel_AlertController  = 1000, ///< 弹出控制器
    GCViewLevel_GiftAnimation    = 2000, ///< 礼物动效
    GCViewLevel_RtcFloat         = 2221, ///< 音视频浮窗
    GCViewLevel_PushView         = 2222, ///< 应用内推送弹窗
    GCViewLevel_Toast            = 99999999, ///< Toast优先级，全局最高
};

typedef NS_ENUM(NSUInteger, GCChatViewLevel) {
    GGChatViewLevel_Default,
    GGChatViewLevel_TableView = 10001,
    GGChatViewLevel_AtTip = 100000,
    GGChatViewLevel_ChatBar = 100001,
    GGChatViewLevel_GiftCombo = 100010,
    GGChatViewLevel_GiftView = 100100,
    GCChatViewLevel_VapView = 100200,
    
};

//用户详情页面前置页面类型
typedef NS_ENUM(NSInteger,GCUserDetailFromType)
{
    GCUserDetailFromTypeNone, // none
    
    GCUserDetailFromTypeHome, //首页
    
    GCUserDetailFromTypeMomentHome, //动态首页
    GCUserDetailFromTypeMomentDetail, //动态详情
    GCUserDetailFromTypeMomentComment, //动态评论
    GCUserDetailFromTypeMomentPraise, //动态点赞
    
    GCUserDetailFromTypeSingleChat, //单聊详情
    GCUserDetailFromTypeFriendList, //好友列表
};

#pragma mark - 分享token类型
typedef NS_ENUM(NSUInteger, GCShareTokenType) {
    GCShareTokenTypeNone,
    GCShareTokenTypeUser = 1,   // 分享用户
    GCShareTokenTypeMoment = 3, // 分享动态
};

#pragma mark - 活动
/// 活动类型
typedef NS_ENUM(NSUInteger, GCActivityJumpType) {
    GCActivityJumpTypeNone,     //无，请求时传None返回所有类型
    GCActivityJumpTypeHtml,     //html
    GCActivityJumpTypeActivity, //对应chatbar里面显示活动类型
};

/// 申请视频推荐状态
typedef NS_ENUM(NSInteger, GCApplyVideoRecommendStatus) {
    GCApplyVideoRecommendStatusNone = 0,   ////未申请
    GCApplyVideoRecommendStatusNoAuth = -1, //不能申请
    GCApplyVideoRecommendStatusReview = 1, //审核中
    GCApplyVideoRecommendStatusReject = 3, //拒绝
    GCApplyVideoRecommendStatusAgree = 11, //同意
};

#pragma mark - 数据增删改操作
typedef NS_ENUM(NSUInteger, GCOperateType) {
    GCOperateTypeNone = 0,       //无
    GCOperateTypeInsert = 1,     //添加
    GCOperateTypeUpdate = 2,     //修改
    GCOperateTypeDelete = 3,     //删除
};

#pragma mark - 娱乐房管理员增删改操作（注：服务端不愿意改枚举，只能在定义一个了😭）
typedef NS_ENUM(NSUInteger, GCOperateAdminType) {
    GCOperateAdminTypeAdd = 0,     //添加
    GCOperateAdminTypeUpdate = 1,     //修改
    GCOperateAdminTypeDelete = 2,     //删除
};

#pragma mark - 搭讪语相关

// 搭讪类型
typedef NS_ENUM(NSUInteger, GCAccostType) {
    GCAccostTypeNone = 0,      //无
    GCAccostTypeWord = 1,      //文本
    GCAccostTypeVoice = 2,     //语音
    GCAccostTypeVideo = 3,     //视频
    GCAccostTypePicture = 4,   //图片
};

// 搭讪审核类型
typedef NS_ENUM(NSUInteger, GCAccostStatuType) {
    GCAccostStatuTypeNone = 0,       //无
    GCAccostStatuTypeIng = 1,     //审核中
    GCAccostStatuTypeSuccess = 2,     //审核通过
    GCAccostStatuTypeFail = 3,     //审核不通过
};

#pragma mark - 帮助反馈地址
// 帮助反馈地址类型类型
typedef NS_ENUM(NSUInteger, GCMineHelpType) {
    GCMineHelpTypeeNone,
    GCMineHelpTypeHome,       ///<帮助反馈首页
    GCMineHelpTypeChat,       ///<聊天相关
    GCMineHelpTypeAccount,       ///<账号问题
    GCMineHelpTypeCoin,       ///<金币问题
    GCMineHelpTypePoint,       ///<积分问题
    GCMineHelpTypeVerify,       ///<认证相关
    GCMineHelpTypeMore,       ///<更多问题
};

#pragma mark - 其他类型H5地址
typedef NS_ENUM(NSUInteger, GCWebUrlType) {
    GCWebUrlTypeNone,
    GCWebUrlTypeTVWall,       ///<电视墙
    GCWebUrlTypeShareInvite,       ///<分享邀请
    GCWebUrlTypeCashout,       ///<提现
    GCWebUrlTypeIntergral,       ///<积分商城
    GCWebUrlTypeShareUser,       ///<分享二维码
    GCWebUrlTypeMoment,       ///<分享链接地址动态
    
    GCWebUrlTypeUser,       ///<分享链接地址用户
    GCWebUrlTypeNotifyGuide,   ///打开通知帮助文档
    GCWebUrlTypeIntimacyDesc,///打开亲密度说明页
    ///
    GCWebUrlTypeTVList,/// tv List
    GCWebUrlTypeActiveData,  // 打开活跃数据
    
    GCWebUrlTypeIncomeData, // 收益数据
    
};


#pragma mark - 支付充值界面类型

typedef NS_ENUM(NSUInteger, GCRechargeUIType) {
    GCRechargeUITypeNormal,           ///< 我的充值页面
    GCRechargeUITypeAlert,            ///< 支付弹窗界面
    GCRechargeUITypeFirstAlert,       ///<首次充值页面
};



#pragma mark -

typedef NS_ENUM(NSUInteger, GCRtcCallSourceType) {
    GCRtcCallSourceType_Private  =1,       ///< 私聊拨打（包括各种私聊的各种提示消息，弹窗)
    GCRtcCallSourceType_HomeNear =2,      ///< 首页附件拨打
    GCRtcCallSourceType_Date     =3,          ///< 约会拨打
    GCRtcCallSourceType_AudioMatch =4,    ///< 语音速配
    GCRtcCallSourceType_VideoMatch =5,    ///< 视频速配
    GCRtcCallSourceType_PersonHomePage =6, ///< 个人主页
    GCRtcCallSourceType_VideoRecommond =7, ///< 视频推荐
    GCRtcCallSourceType_VideoShow =8,      ///< 视频秀
    GCRtcCallSourceType_AutoAlertCall = 9, /// 自动拨打弹框提示
    
    GCRtcCallSourceType_Other = 99,         ///< 其他
};


#pragma mark - 道具 聊天卡、视频卡、语音卡
typedef NS_ENUM(NSUInteger, GCKnapsackPropType){
    GCKnapsackPropType_Box           =6,         ///< 宝箱
    GCKnapsackPropType_ChatCard      =7,        ///< 聊天卡
    GCKnapsackPropType_VideoCard     =8,         ///< 视频卡
    GCKnapsackPropType_VoiceCard     =9,         /// 语音卡
};

typedef NS_ENUM(NSUInteger, GCYiDunTrackType){
    GCYiDunTrackType_Login           =1,         ///< 登录注册
    GCYiDunTrackType_ChatText        =2,        ///< 发送文本
   
};


typedef NS_ENUM(NSUInteger, GCChatGiftViewCloumnType) {
    GCChatGiftViewCloumnType_Normal,///<送礼
    
    GCChatGiftViewCloumnType_Bag,///<背包
    
};
#endif /* GCDefines_Enum_h */
