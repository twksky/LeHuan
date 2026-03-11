//
//  GCDefines_Enum.h
//  Pods
//
//  Created by alfie on 2022/1/6.
//
//  全局枚举定义文件

#ifndef GCDefines_Enum_h
#define GCDefines_Enum_h

#pragma mark - 通用

/// 接口请求OP
typedef NS_ENUM(NSUInteger, GCReqOp){

    GCReqOp_SendVerificationCode = 3, ///< 发送短信验证码
    GCReqOp_LoginAndRegister     = 4, ///< 登录注册
    GCReqOp_Logout               = 5, ///< 退出登录
    GCReqOp_LoginByToken         = 6, ///< Token登录
    GCReqOp_LoginInfo            = 7, ///< 第三方授权登录信息
    GCReqOp_SetPassword          = 8, ///< 设置、修改密码
    GCReqOp_BindPhone            = 9, ///< 绑定修改手机号
    GCReqOp_PerfectInfo          = 10, ///< 注册后的完善资料
    GCReqOp_UpdateInfo           = 11, ///< 修改资料
    GCReqOp_UpdateLocation       = 12, ///< 更新定位（经纬度）

    GCReqOp_SendMsg                   = 13, ///< 发送单聊会话消息
    GCReqOp_ReceivedMsg               = 14, ///< 收到单聊会话消息
    GCReqOp_MarkMsgAsRead             = 15, ///< 消息标记为已读
    GCReqOp_RecallMessage             = 16, ///< 撤回单聊消息
    GCReqOp_DeleteMessage             = 17, ///< 删除单聊消息
    ///<

    // 收到80200、80201、80231、80232
    GCReqOp_MessageReceipt           = 19, /// 消息回执

    GCReqOp_ReceivedMsgArrOK               = 20, ///< 收到34单聊会话消息回执

    GCReqOp_ClearOfflineConversations = 21, ///< 清空离线会话
    GCReqOp_GetOfflineConversations   = 22, ///< 获取离线会话列表
    GCReqOp_GetChatHistory            = 23, ///< 获取单条会话历史消息

    GCReqOp_AccountExist  = 24, ///< 账号是否存在
    GCReqOp_ValidateCode  = 25, ///< 提前验证验证码
    GCReqOp_GetSystemHistory  = 26, ///< 系统通知历史消息
    
    GCReqOp_ReceivedMsgArr               = 34, ///< 收到单聊会话消息，和14 GCReqOp_ReceivedMsg 一样，但是是一个数组

    GCReqOp_VoiceSignStatus    = 40, ///< 语音签名录制状态
    GCReqOp_VoiceSignText      = 41, ///< 获取语音签名文本
    GCReqOp_VoiceSignUpload    = 42, ///< 录制语音签名
    GCReqOp_GetAuthUserToken   = 43, ///< 实名认证token
    GCReqOp_GetAuthUserResult  = 44, ///< 实名认证结果
    GCReqOp_AuthUserFaceCheck  = 45, ///< 头像与人脸比对
    GCReqOp_VoiceSignPraise    = 46, ///< 点赞(语音签名)
    GCReqOp_VoiceSignIsPraised = 47, ///< 是否已点赞(语音签名)
    GCReqOp_GetMyAuthList      = 48, ///< 我的认证列表
    GCReqOp_WriteOffAccount    = 49, ///< 注销账号

    GCReqOp_SendGroupMsg    = 50, ///< 发送群消息
    GCReqOp_GetGroupHistory = 51, ///< 获取群历史记录

    GCReqOp_TaskSignIn        = 52, ///< 签到
    GCReqOp_GetTaskSignInList = 53, ///< 签到奖励列表

    GCReqOp_GetTaskSignInListNew = 54, ///< 10天签到列表
    
    GCReqOp_SendFamilyTopMsg = 55, ///发送群组置顶消息
    GCReqOp_GetFamilyTopMsg  = 56, ///获取群组置顶消息
    ///
    GCReqOp_VisiteMeInfo     = 57, /// 谁看过我

    GCReqOp_CancelWriteOffAccount    = 60, ///< 撤销注销账号
    ///<
    GCReqOp_SetUroraAlias    = 70, ///<//设置极光推送别名绑定


    GCReqOp_OssConfig            = 100, ///< oss配置，服务器时间
    GCReqOp_VersionCheck         = 101, ///< 版本更新检查
    GCReqOp_AgoraToken           = 110, ///< 获取声网Token
    GCReqOp_UserLabel           = 140, ///< 用户可选标签列表
    GCReqOp_MyPage              = 149,  ///<我的页面
    GCReqOp_GetUserInfo          = 150, ///< 查看用户基本资料
    GCReqOp_CreateFamily         = 151, ///< 创建家族
    GCReqOp_GetFamilyHome        = 152, ///< 家族首页
    GCReqOp_GetUserInfoDetail    = 153, ///< 用户首页信息
    GCReqOp_LikeUser             = 154, ///< 发送心动
    GCReqOp_GetUserInfoMoment    = 155, ///< 用户首页动态,分页拉
    GCReqOp_GiftWall             = 156, ///< 用户礼物墙

    GCReqOp_FamilyFocusOn        = 163, ///< 关注、取消关注
    GCReqOp_FamilyApply          = 164, ///< 申请加入家族
    GCReqOp_FamilyExit           = 165, ///< 退出家族
    GCReqOp_FamilyMemberList     = 166, ///< 家族成员列表
    GCReqOp_FamilyApplyManager   = 167, ///< 申请处理
    GCReqOp_FamilyApplyRecord    = 168, ///< 申请记录
    GCReqOp_FamilyExitRecord     = 169, ///< 退出记录
    GCReqOp_FamilyRemoveMember   = 170, ///< 移除成员
    GCReqOp_FamilyMemberSearch   = 171, ///< 搜索成员
    GCReqOp_FamilySearch         = 172, ///< 搜索家族

    GCReqOp_ChatRoomSameCity     = 173, ///< 同城聊天室列表
    GCReqOp_ChatRoomRecentVisit  = 174, ///< 最近访问聊天室列表
    GCReqOp_ChatRoomFocusOn      = 175, ///< 关注聊天室列表
    GCReqOp_FamilyBannedMember   = 176, ///< 禁言家族成员
    GCReqOp_SetMemberRole        = 177, ///< 设置群成员角色
    GCReqOp_FamilyMemberRoleSet  = 177, ///< 设置家族成员角色
    GCReqOp_ChatRoomGov          = 178, ///< 官方聊天室列表
    GCReqOp_SetHomeFilterAccount = 179, ///< 账号搜索用户
    
    GCReqOp_UserSearch           = 180, /// 用户搜索
    
    GCReqOp_FamilyVisitChatView        = 180, ///< 进入家族聊天页
    GCReqOp_FamilyExitChatView         = 181, ///< 离开家族聊天页
    GCReqOp_GetFamilyList              = 182, ///< 家族列表
    GCReqOp_GetFamilyPermission        = 183, ///< 家族权限
    GCReqOp_GetFamilyUpdate            = 184, ///<家族信息修改
    GCReqOp_GetFamilyUpdateLeaderLetIn = 185,///<转让族长
    GCReqOp_MyFamilyInfo               = 186, ///< 我的家族
    GCReqOp_CreateFamilyPremission     = 187, ///< 创建家族的权限
    GCReqOp_GetVisitHistory            = 189, ///< 谁看过我/我看过谁
    GCReqOp_FamilyDissolve             = 190, ///<解散家族
    GCReqOp_GetRecommendFamily         = 191, ///<推荐家族
    GCReqOp_FamilySignIn               = 192, ///< 家族签到

    GCReqOp_GuardianList            = 194, ///<守护列表
    GCReqOp_GuardianClear           = 195, ///<清除守护
    GCReqOp_GuardianBecomeCondition = 196, ///<成为守护条件
    GCReqOp_GuardianBecome          = 197, ///<成为守护天使
    GCReqOp_GuardianAnonymous       = 198, ///<匿名守护
    GCReqOp_GuardianInfo            = 199, ///<守护天使信息

    GCReqOp_GetCloseRelationList = 200, ///< 亲密列表
    GCReqOp_GetFriendList        = 201, ///< 好友列表
    GCReqOp_GetAttentionList     = 202, ///< 关注列表
    GCReqOp_GetFansList          = 203, ///< 粉丝列表
    GCReqOp_PayAttention         = 204, ///< 关注
    GCReqOp_CancelAttention      = 205, ///< 取消关注
    GCReqOp_RemoveFans           = 206, ///< 移除粉丝
    GCReqOp_RemoveIntimacy       = 207, ///< 移出亲密
    GCReqOp_GetFamilyMember      = 208, ///< 家族成员信息【ids】
    GCReqOp_ApplyJoinFamily      = 209, ///< 一键申请加入家族
    GCReqOp_ChatSqualAll         = 220, ///< 全部聊天室列表

    GCReqOp_BlockOrUnBlock       = 250, ///< 拉黑/解除拉黑
    GCReqOp_BlockList            = 251, ///< 拉黑用户列表
    GCReqOp_RemarkUser           = 252, ///< 修改对其他用户的设置（设置备注名，是否展示在亲密列表）

    GCReqOp_MessageQuestList  = 254,///<消息问答列表
//    GCReqOp_IceBreakList      = 255,///<破冰提示语列表533（替换原来255）。
    GCReqOp_GetBannerList     = 256,///<banner列表
    GCReqOp_GetFamilyRankList = 257,///<家族成员 魅力/土豪 排行榜获取
    GCReqOp_FamilyJoinRedPack           = 260,///<家族加入红包信息
    GCReqOp_UpdateFamilyJoinRedPack     = 261,///<更新家族加入红包信息
    GCReqOp_AddUpdateFamilyJoinRedPack  = 262,///<增加家族红包池金币
    GCReqOp_RedPacketSend          = 300, ///< 发红包
    GCReqOp_RedPacketReceiveInfo   = 301, ///< 红包领取情况
    GCReqOp_RedPacketReceive       = 302, ///< 领取红包
    GCReqOp_RedPacketUnReceiveList = 303, ///<群内未领取的红包

    GCReqOp_SendAirdrop           = 320, ///< 发空投
    GCReqOp_AirdropReceiveDetail  = 321, ///< 空投领取详情
    GCReqOp_ReceiveAirDrop        = 322, ///< 领取空投
    GCReqOp_GetUnreceivedAirDrops = 323, ///< 获取未领取的空投队列
    GCReqOp_AirdropList           = 324, ///< 同步空投信息

    GCReqOp_RtcInfo   = 361, ///< 音视频通话检查，(对方收费，是否免打扰)
   // GCReqOp_RtcStart  = 362, ///< 通话开始（双方都加入房间），用于服务端开始扣费，只需要发起方调用
    // 久久爱 改成363
    GCReqOp_RtcStart  = 363, ///< 通话开始（双方都加入房间），用于服务端开始扣费，只需要发起方调用
    GCReqOp_RtcEnd    = 364, ///< 通话正常结束，用于服务端结束扣费，只需要发起方调用
    GCReqOp_RtcPing   = 365, ///< 通话心跳
//    GCReqOp_RtcCountDown   = 366, ///<  通话界面时间小于60s开始倒计时
    GCReqOp_RtcCountDown   = 366001, ///<  新的 通话界面时间小于60s开始倒计时

    GCReqOp_Report          = 400, ///< 举报
    GCReqOp_ReportTypeList  = 401, ///< 举报类型列表
    GCReqOp_GetReportList   = 402, ///< 获取举报列表
    GCReqOp_GetReportDetail = 403, ///< 获取举报详情

    GCReqOp_RechargeInfo         = 500, ///< 充值页面详情
    GCReqOp_RechargePre          = 501, ///< 充值预下单
    GCReqOp_CoinRecord           = 502, ///< 金币收支记录
    GCReqOp_Wallet               = 503, ///< 钱包余额信息 新的用5031
    GCReqOp_GiveGift             = 504, ///< 送礼
    GCReqOp_GiveGiftInAudioRoom  = 510, ///< 语聊房送礼

    GCReqOp_IapVer               = 505, ///< 苹果支付验证
    GCReqOp_GetNobleList         = 506, ///< 贵族列表
    GCReqOp_GetNobleOrder        = 507, ///< 预购贵族订单
    GCReqOp_PayNobleOrder        = 508, ///< 苹果支付购买VIp订单查询
    GCReqOp_PointRecordList      = 509, ///< 积分收益记录
    GCReqOp_GetWithdrawDetail    = 511, ///< 提现记录详情
    GCReqOp_WithdrawRecordReq    = 512, ///< 提现记录列表
    GCReqOp_FirstRecharge        = 513, ///< 首充活动
    ///<
    ///<根据上次充值记录，下次进行充值默认选择高一阶档位，场景：首充弹窗、快捷充值、充值面板
    //op 513, 500 增加一个字段 default int64  ，默认商品的商品ID

    GCReqOp_GetMyProp            = 515,///< 获取我的道具
    ///<
    GCReqOp_OpenTreasureBox              = 516, ///< 开宝箱
    GCReqOp_GetMyAllKnapsack     = 517, ///< 全部背包
    GCReqOp_GetMyAllGift         = 518, ///<  所有礼物
    ///<
    GCReqOp_GetMyAllMember       = 519, ///<  获取所有会员

    GCReqOp_GiveGiftNew          = 514, ///< 送礼 新
    ///<
    GCReqOp_VipOrderList         = 520, ///< vip 商品列表
    GCReqOp_VipOrderPre          = 521, ///< vip 商品购买
    ///<

    // 充值挽留接口
    GCReqOp_RechargeRetainReply = 530,
    
    GCReqOp_CustomWord      = 531,///<自定义常用语
    ///<operate（int） //1 新增 2 删除
    ///<content（string） //内容
    ///<id（int） //删除的id
    GCReqOp_CustomWordList      = 532,///<自定义常用语列表
    ///<items（array<dic>） //   id,  content,  status1审核中 2通过 3拒绝
    GCReqOp_IceBreakList      = 533,///<破冰提示语列表，533（替换原来255）。

    // 女性昨日收益
    GCReqOp_YesterdayIncomeReply = 534,

    //查询不能使用卡的对象 聊天卡、视频卡、语音卡
    GCReqOp_FreeCardInfo = 535,


    // 在线隐藏
    GCReqOp_OnlineInvisibility = 536,

    // 冻结账号
    GCReqOp_FreezeWithDrawal = 537, ///< 提现冻结

    ///结束通话返回亲密度和积分
    GCReqOp_EndRtcPointIntimacy = 538,

    // 获取等级价格信息
    GCReqOp_LevelPriceInfo = 539,
    
    // 用户收益明细
    GCReqOp_UserIncomeStatics = 542,
    
    //今日活跃
    GCReqOp_UserActiveStatics = 543,
    
    GCReqOp_GetUseDecoration = 544, ///< 使用我的装扮
    GCReqOp_SignFissionRsp = 5441, ///< 查询下是不是需要签合同
    ///<
    GCReqOp_shiwu_realGiftList = 5442, ///<祝福语
    GCReqOp_shiwu_realGiftPage = 5443, ///<收到、送出实物礼物界面 1get 1give
//    GCReqOp_shiwu_receiveRealGift = 5444, ///<不需要要这个接口
    GCReqOp_shiwu_exchangeRealGift = 5445, ///<
    GCReqOp_shiwu_backRealGiftPicture = 5446, ///<返图
    
    GCReqOp_shiwu_piaoping = 5447, ///< //礼物飘屏
    ///<
    GCReqOp_shiwu_realGiftRank = 5451,// 真实礼物排行
    
    GCReqOp_shiwu_yuanyi = 5452,// 我愿意
    
    /// 获取活动数据
    GCReqOp_GetActivityInfo = 545,
    
    
    
    GCReqOp_GetMyAllSecoration = 546  ,///< 获取我的装扮
    
    
    GCReqOp_VideoMatchIntervalTime = 547, ///< 视频速配弹窗间隔时间
    ///<
    GCReqOp_FemaleStatus    = 548,   ///< 查询女性用户的状态
    
    GCReqOp_PhotoAdd = 600, ///<添加照片
    GCReqOp_PhotoDelete = 601, ///<删除照片
    GCReqOp_PhotoPozDrag = 603, ///<拖拽修改照片位置
    GCReqOp_PhotoList = 604, ///<照片列表
    GCReqOp_RealPhotoList = 605, ///<真人照片列表

    GCReqOp_CallDuration = 606, /// 获取通话时长
    
    GCReqOp_PicBurnAfterReading = 607, /// 图片（阅后即焚）
    GCReqOp_PicBurnAfterReadingSecret = 608, /// 图片（阅后即焚）
    ///
    GCReqOp_wish_redbot = 609, /// 展示待查收
    ///
    GCReqOp_wish_yindao_ok = 610, /// 确认引导完成
    GCReqOp_wish_WishConfirmProto = 611, /// 展示待查收
        
    GCReqOp_ChargeSetting = 700, ///< 收费设置
    GCReqOp_BeautySetting = 701, ///< 美颜设置
    GCReqOp_NobleSetting = 702, ///< 贵族设置
    GCReqOp_PrivateSetting = 703, ///< 隐私设置
    GCReqOp_CommontSetting = 704, ///<通用设置
    GCReqOp_NotiSetting = 705, ///<通知设置
    GCReqOp_GetSetting = 706, ///<设置信息
    GCReqOp_GetChargeSettingsList = 707, ///<收费设置列表
    GCReqOp_GetTaskList = 708, ///<任务中心

    GCReqOp_GetHomeList = 800, ///< 首页推荐、附近的人
    GCReqOp_GetHomeFilterIndexSearch = 801, ///<首页搜索条件
    GCReqOp_SetHomeFilterIndexSearch = 802, ///<首页搜索条件更改

   // GCReqOp_StartAudioMatch = 803, ///< 开始语音匹配
   // GCReqOp_EndMatch = 804, ///< 取消音视频匹配


    GCReqOp_StartAudioMatch = 820, ///< 开始匹配
    GCReqOp_EndMatch = 821, ///< 取消音视频匹配

    GCReqOp_RtcMatchBulletScreen  = 805, ///< 音视频速配弹幕
    GCReqOp_MatchInfo = 806, ///< 检查音视频速配条件
    
    GCReqOp_CancelMatch = 821, ///<取消速配
    GCReqOp_AccpetMatch = 822, ///<接受速配
    
    GCReqOp_RejectMatch = 823, /// 拒绝速配
    
    ///< 获取视频速配，推荐用户列表
    
    GCReqOp_VideoMatchList = 824, /// 获取视频速配，推荐用户列表
    
   // GCReqOp_GetStart

    GCReqOp_GetFemalMatchInfo = 824, ///<获取速配女用户展示


    GCReqop_UserAppeal      = 850, ///用户申诉
    GCReqop_UserStatusCheck = 851, ///用户封禁状态检测
    GCReqop_FamilyStatusCheck = 852, ///家族冻结状态检测
    ///
    GCReqop_ChoiceUserPickup = 853,//选中搭讪语请求

    GCReqOp_HeartBeat = 888, ///< 心跳
    ///<

    GCReqOp_TouchPage = 890, ///< 触碰调用

    GCReqOp_productWayBind = 901, ///绑定
    GCReqOp_productWay = 902, ///方式
    ///<
    GCReqOp_productWayInfo = 903, ///< list
    GCReqOp_productHetong = 904, ///< 合同
    GCReqOp_productHetongok = 905, ///< 接受合同
    GCReqOp_withdrawBankcard = 906, ///< 银行卡
    GCReqOp_withdrawAlicard = 907, ///< ali
    GCReqOp_withdrawWXcard = 908, ///< wx
    
    
    GCReqOp_MomentPublish       = 1001, ///< 发布动态
    GCReqOp_MomentDelete        = 1002, ///< 删除动态
    GCReqOp_MomentLike          = 1003, ///< 点赞动态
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


    ///
    GCReqOp_FamilyActivityList  = 1100, ///< 活动banner列表
    GCReqOp_FamilyPrestige      = 1101,     ///< 家族威望等级
    GCReqOp_AssistanMessageList = 1110,     ///< 活动消息列表


    GCReqOp_HotChatCompoundConfig = 1200, ///<热聊合成能量配置
    GCReqOp_HotChatAddGift        = 1201, ///<热聊合成能量添加礼物
    GCReqOp_HotChatCompound       = 1202, ///<热聊合成能量合成
    GCReqOp_HotChatReturnGift     = 1203, ///<热聊合成返回礼物到背包
    GCReqOp_HotChatEnergyRecordList      = 1204, ///<能量记录列表
    GCReqOp_HotChatGiftAdded      = 1205, ///<热聊合成获取已添加礼物
    GCReqOp_HotChatCheckEnergy      = 1209, ///<热聊使用能量检查
    GCReqOp_HotChatWithEnergyBecomeGuardian      = 1210, ///<热聊使用能量成为守护天使

    GCReqOp_AccostList           = 1300, ///< 用户自定义搭讪语列表
    GCReqOp_UpdateAccost         = 1301, ///< 增删改 搭讪语
    
    GCReqOp_UpdateAccost_userChangePickupV2           = 1302, // 增删改搭讪语 v2请求
    GCReqOp_AccostList_userPickupV2           = 1303,  //自定义搭讪语列表v2
    
    GCReqOp_UploadLog            = 1310, ///< 上传日志
    GCReqOp_SetInviteCode        = 1311, ///< 设置邀请码
    GCReqOp_GetInviceIncome      = 1312, ///< 获取邀请收益
    GCReqOp_AuthAliyunDeviceToken   = 1320, ///< 检查阿里云设备指纹是否一致
    GCReqOp_UpdateAliyunDeviceToken = 1321, ///< 更新阿里云设备指纹
    GCReqOp_GetAliyunAuthToken      = 1322, ///< 获取阿里云人脸识别token

    GCReqOp_ApplyVideoRecommend   = 1400, ///< 申请视频推荐
    GCReqOp_GetVideoRecommendList = 1401, ///< 获取推荐视频列表
    GCReqOp_GetVideoRecommendUser = 1402, ///< 获取一个视频推荐用户
    GCReqOp_GetVideoRecommendInfo = 1403, ///< 获取个人推荐视频信息

    GCReqOp_GetIntimacyInfoList    = 1500, ///< 获取亲密度等级说明信息
    ///<
    ///<
    ///<
    GCReqOp_FateRecommendSwitch    = 1600, ///< 缘分推荐开关
    GCReqOp_FateRecommendQuery    = 1601, ///<获取缘分推荐 //不要了
    GCReqOp_FateGetSwitchStatus    = 1602, ///< 获取缘分开关状态

    GCReqOp_GetAgoraRoomInfo        = 2000, ///< 获取语聊房声网信息
    GCReqOp_SendAudioRoomMsg        = 2001, ///< 发送语聊房消息
    GCReqOp_GetAudioRoomHistoryMsg  = 2002, ///< 获取语聊房历史消息
    GCReqOp_GetCurrentAudioRoom     = 2003, ///< 获取当前所在语聊房
    GCReqOp_GetAudioRoomList        = 2004, ///< 获取语聊房列表
    GCReqOp_CreateAudioRoom         = 2005, ///< 创建语聊房
    GCReqOp_CloseAudioRoom          = 2006, ///< 关闭语聊房
    GCReqOp_UpdateAudioRoomInfo     = 2007, ///< 更新语聊房信息
    GCReqOp_JoinAudioRoom           = 2008, ///< 加入语聊房间
    GCReqOp_LeaveAudioRoom          = 2009, ///< 离开语聊房间
    GCReqOp_AudioRoomOpenStatus     = 2010, ///< 语聊状态更新（上锁、解锁）
    GCReqOp_AudioRoomTopHot         = 2011, ///< 当前群内最热语聊房
    GCReqOp_ClearAudioRoomHot       = 2012, ///< 清空语聊房热度
    GCReqOp_AudioRoomRank           = 2013, ///< 语聊房排行榜单
    GCReqOp_AudioRoomOnline         = 2014, ///< 语聊房在线用户
    GCReqOp_AudioRoomExtUserInfo    = 2015, ///< 用户拓展字段
    GCReqOp_AudioRoomRemoveMember   = 2016, ///< 将用户踢出语聊房
    GCReqOp_AudioRoomTopThreeRank   = 2017, ///< 语聊房送礼榜前三
    GCReqOp_AudioRoomUpdateRank     = 2018, ///< 通知服务器更新语聊房送礼前三榜
    GCReqOp_OnMic                   = 2020, ///< 上麦
    GCReqOp_OffMic                  = 2021, ///< 下麦
    GCReqOp_MuteMic                 = 2022, ///< 麦位静音
    GCReqOp_UnmuteMic               = 2023, ///< 取消麦位静音
    GCReqOp_LockMic                 = 2024, ///< 麦位上锁
    GCReqOp_UnlockMic               = 2025, ///< 麦位解锁
    GCReqOp_SwitchMic               = 2026, ///< 移动麦位
    GCReqOp_GetMicList              = 2027, ///< 获取麦位列表
    GCReqOp_InviteMemberOnMic       = 2028, ///< 邀请上麦
    GCReqOp_AcceptOnMicInvitation   = 2029, ///< 接受上麦邀请

    GCReqOp_AudioPlayRoom_GetAgoraRoomInfo       = 3000, ///< 娱乐语聊房—获取语聊房声网信息
    GCReqOp_AudioPlayRoom_SendMsg                = 3001, ///< 娱乐语聊房—发送语聊房消息
    GCReqOp_AudioPlayRoom_GetHistoryMsg          = 3002, ///< 娱乐语聊房—获取语聊房历史消息
    GCReqOp_AudioPlayRoom_GetRoomInfo            = 3003, ///< 娱乐语聊房—获取房间信息
    GCReqOp_AudioPlayRoom_GetRoomList            = 3004, ///< 娱乐语聊房—获取语聊房列表
    GCReqOp_AudioPlayRoom_CreateRoom             = 3005, ///< 娱乐语聊房—创建语聊房
//    GCReqOp_AudioPlayRoom_CloseAudioRoom          = 3006, ///< 娱乐语聊房—关闭语聊房
    GCReqOp_AudioPlayRoom_UpdateRoomInfo         = 3007, ///< 娱乐语聊房—更新语聊房信息
    GCReqOp_AudioPlayRoom_JoinRoom               = 3008, ///< 娱乐语聊房—加入语聊房间
    GCReqOp_AudioPlayRoom_LeaveRoom              = 3009, ///< 娱乐语聊房—离开语聊房间
//    GCReqOp_AudioPlayRoom_AudioRoomOpenStatus     = 3010, ///< 娱乐语聊房—语聊状态更新（上锁、解锁）
//    GCReqOp_AudioPlayRoom_GetTopInfo         = 3011, ///< 娱乐语聊房—顶部信息
    GCReqOp_AudioPlayRoom_ClearHot                = 3012, ///< 娱乐语聊房—清空语聊房热度
    GCReqOp_AudioPlayRoom_GetRankList             = 3013, ///< 娱乐语聊房—排行榜单
    GCReqOp_AudioPlayRoom_GetOnlineUser           = 3014, ///< 娱乐语聊房—在线用户
    GCReqOp_AudioPlayRoom_GetUserInfoExt          = 3015, ///< 娱乐语聊房—用户拓展字段
    GCReqOp_AudioPlayRoom_RemoveMember            = 3016, ///< 娱乐语聊房—将用户踢出语聊房
    GCReqOp_AudioPlayRoom_TopThreeRank            = 3017, ///< 娱乐语聊房—送礼榜前三
    GCReqOp_AudioPlayRoom_UpdateRank              = 3018, ///< 娱乐语聊房—通知服务器更新送礼前三榜
    GCReqOp_AudioPlayRoom_OnMic                   = 3020, ///< 娱乐语聊房—上麦
    GCReqOp_AudioPlayRoom_OffMic                  = 3021, ///< 娱乐语聊房—下麦
    GCReqOp_AudioPlayRoom_MuteMic                 = 3022, ///< 娱乐语聊房—麦位静音
    GCReqOp_AudioPlayRoom_UnmuteMic               = 3023, ///< 娱乐语聊房—取消麦位静音
    GCReqOp_AudioPlayRoom_LockMic                 = 3024, ///< 娱乐语聊房—麦位上锁
    GCReqOp_AudioPlayRoom_UnlockMic               = 3025, ///< 娱乐语聊房—麦位解锁
    GCReqOp_AudioPlayRoom_SwitchMic               = 3026, ///< 娱乐语聊房—移动麦位
    GCReqOp_AudioPlayRoom_GetMicList              = 3027, ///< 娱乐语聊房—获取麦位列表
    GCReqOp_AudioPlayRoom_InviteMemberOnMic       = 3028, ///< 娱乐语聊房—邀请上麦
    GCReqOp_AudioPlayRoom_AcceptOnMicInvitation   = 3029, ///< 娱乐语聊房—接受上麦邀请
    GCReqOp_AudioPlayRoom_GetOnMicRequestList     = 3030, ///< 娱乐语聊房—获取麦位申请列表
    GCReqOp_AudioPlayRoom_RequestOnMic            = 3031, ///< 娱乐语聊房—申请上麦
    GCReqOp_AudioPlayRoom_OperationOnMicRequest   = 3032, ///< 娱乐语聊房—上麦申请操作管理
    GCReqOp_AudioPlayRoom_GetAdminList            = 3050, ///< 娱乐语聊房—获取管理员列表
    GCReqOp_AudioPlayRoom_OperationAdmin          = 3051, ///< 娱乐语聊房—管理员操作管理
    GCReqOp_AudioRoom_GetjoinToken                = 3052, ///< 语聊房—获取语聊房加入token

    GCReqOp_AudioPlayRoom_GetReserveGiftList      = 3101, ///< 娱乐语聊房—拍拍底价礼物表
    GCReqOp_AudioPlayRoom_SetReserveGift          = 3102, ///< 娱乐语聊房—设置底价礼物
    GCReqOp_AudioPlayRoom_AuctionBid              = 3103, ///< 娱乐语聊房—拍拍房出价
    GCReqOp_AudioPlayRoom_AuctionStatusChange     = 3104, ///< 娱乐语聊房—拍拍房流程变更
    GCReqOp_AudioPlayRoom_GetAuctionedRecord      = 3105, ///< 娱乐语聊房—拍拍记录
    GCReqOp_AudioPlayRoom_GetMatchMakingLevelInfo = 3201, ///< 娱乐语聊房—获取相亲房档位信息（动画、心动值）
    GCReqOp_AudioPlayRoom_UpdateMatchMakingStatus = 3202, ///< 娱乐语聊房—相亲房流程变更
    GCReqOp_AudioPlayRoom_MatchMakingSelectedUser = 3203, ///< 娱乐语聊房—相亲房选择心动用户
    ///<
    ///<
    ///<
    GCReqOp_NativePaySuccess = 4001, ///<购买vip成功通知

    GCReqOp_AutoCloseRtcCall = 4100,///< 音视频通话异常主动关闭

    ///<
    ///<
    GCReqOp_RollChat = 4200, ///< 滚动聊天

    GCReqOp_GetUserOnlineReq = 4500, ///<查询用户在线状态接口
    ///<
    GCReqOp_GetUserOnlineReqV2 = 4501, ///<查询用户在线状态接口（V2）
    ///<
    GCReqOp_QueryRoamMsgRsp = 4510, ///<查询GPS漫游信息

    GCReqOp_UpdateRoamReq = 4511, ///<更新漫游信息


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
    ///<
    GCReqOp_AppConfigQuery = 4900, ///< // 获取App配置（美颜参数保存）
    GCReqOp_AppConfigUpdate = 4901, ///< // // 更新App配置


    GCReqOp_NotifyRealDuration  = 5001, ///< 推送实际通话时长指令
    GCReqOp_NotifyCallPunishment  = 5004, ///< 积分校准
    GCReqOp_Wallet_hefu = 5031,//旧的是503
    GCReqOp_Wallet_productList = 900,//productList


//    GCReqOp_GetWithdrawList  = 7103, ///< 提现商品
//    GCReqOp_SendWithdraw  = 7104, ///< 发起提现
    GCReqOp_TVAnimationResource  = 7300, ///< 电视墙json资源
    ///<
    GCReqOp_TVWall  = 7311, ///< 电视墙json资源


    GCReqOp_GiftSync     = 5000, ///< 全局礼物数据同步
    GCReqOp_GlobalConfig = 5010, ///< 通用全局配置
    GCReqOp_HttpJsToken  = 6000, ///< 生成http使用的token
    GCReqOp_ShareToken   = 6001, ///< 生成分享到微信的token
//    GCReqOp_RtcException = 9001, ///< 音视频通话异常通知
    GCReqOp_LoginByOther = 9999, ///< 其他设备登录
    GCReqOp_LoginByOther99999 = 99999, ///< 其他设备登录
    ///<
    GCReqOp_SubmitYiduRisk = 30001, /// 上传智能风控
    ///<
    GCReqOp_SystemOnlineMessage = 10000, ///< 系统在线通告

    GCReqOp_SystemMsg   = 200000001, ///< 系统通知
    GCReqOp_FamilySystemMsg   = 200000002, ///< 群聊系统通知

};


/// 错误码
typedef NS_ENUM(NSUInteger, GCResponseCode){
    
    // 服务端Code
    GCResponseCodeSuccess = 200, ///< 成功
    GCResponseCodeFailed  = 400, ///< 失败
    
    GCResponseCodeFailed_GuardEnergyNotEnough = 601, ///< 兑换守护,能量不足
    GCResponseCodeAccountRevoking = 602, ///< 账号注销中
    GCResponseCodeAccountRevoked = 603, ///< 账号已注销
    GCResponseCodePerfectInfoBindCodeFailed = 604, ///< 完善资料绑定邀请码错误
    GCResponseCodeFailed_Refresh = 605, ///< toast并且刷新数据
    GCResponseCodeFailedSendMsg_Sensitive = 623,///<敏感词
    
    GCResponseCodeRoomBanned = 702,///< 房间被封禁

    GCResponseCodeFailedGiftPriceChange         = 800,///<礼物价格有更新
    GCResponseCodeFailedGiftSoldout             = 801,///<礼物下架
    GCResponseCodeFailedLackCoinNoRecharged     = 802,///<未充值过，余额不足
    GCResponseCodeFailedLackCoin                = 803,///<充值金币余额不足
    GCResponseCodeFailedGiftNoble               = 804,///<贵族礼物，贵族才能发

    GCResponseCodeFailedSendMsg_Block           = 805, ///< 发送消息，被拉黑或拉黑别人提示
    GCResponseCodeFailedSendMsg_UnAuth          = 806, ///< 发送消息，未认证
    
    GCResponseCodeFailedLackCoinTotal           = 807,///<总余额不足

    GCResponseCodeFailedKnapsackGift            = 808 ,///<背包礼物扣除失败
    
    GCResponseCodeFailedIAPServiceCheck         = 900,///<支付服务端验证失败，删除本地订单

    GCResponseCodeFailedSendMsg_901             = 901, ///< 发送消息失败，亲密度不够 图片、视频提示
    GCResponseCodeFailed_FamilyApplyLose        = 902, ///< 家族审核失效
    GCResponseCodeFailed_FamilyAlreadyJoined    = 903, ///< 已经加入该家族
    
    GCResponseCodeFailedAirdropOff     = 960, ///<空投已下架
    
    GCResponseCodeFailedSendMsg_FamilyFreed     = 908, ///<家族冻结
    GCResponseCodeFailed_FamilyDiss     = 909, ///< 家族解散

    GCResponseCodeFailedBuyLowNoble       = 910, ///< 不允许购买更低级的会员
    
    GCResponseCodeFailedAuditEnv = 5000,///登录审核环境账号
    
    GCResponseCodeNeedsLogin = 9999, ///< 需要重新登录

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

    GCResponseCodeEnterAudioRoom_AlreadyIn = 82000, ///< 跳转语聊房错误，已经在语聊房中

    GCResponseCodeError_88001 = 88001, ///< 内部错误88001
};

/// Tabbar
typedef NS_ENUM(NSUInteger, GCTabBarItemType) {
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
    GCUnreadBusinessTypeRoom,               //互动交友tab
    GCUnreadBusinessTypeIM,                 //消息tab
    GCUnreadBusinessTypeMine,               //我的tab
    GCUnreadBusinessTypeOther,              //其他节点，不统计入各个tab
    
    GCUnreadBusinessTypeMomentNotify,       //动态通知
    GCUnreadBusinessTypeMomentAttention,    //动态关注
    
    GCUnreadBusinessTypeMineVisitMeAttention,    //我的看过我的
    GCUnreadBusinessTypeIMChat,              //会话列表红点
    GCUnreadBusinessTypeIMSquare,            //聊天广场
};

/// 文件类型
typedef NS_ENUM(NSUInteger, GCFileType){
    GCFileTypeFile,         ///< 文件
    GCFileTypeImage,        ///< 图片
    GCFileTypeVideo,        ///< 视频
    GCFileTypeVideoImage,   ///< 视频封面
    GCFileTypeVoice,        ///< 语音
    GCFileTypeImagefen,        ///< 图片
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
    GCMessageType_Redpacket = 6, ///< 红包
    GCMessageType_Voice     = 7, ///< 语音消息
    GCMessageType_Gift      = 8, ///< 礼物消息
    GCMessageType_QuestionAnswer = 9, ///< 问答消息
    GCMessageType_Image_fen = 10, ///< 图片（阅后即焚）
    GCMessageType_wish = 11, ///< 心愿卡片
    GCMessageType_levelup = 12, ///< 心愿升级
    
    
    GCMessageType_GiftNew   = 82, ///< 礼物消息(新)

    
    GCMessageType_ReceivedBlackListOperation  = 502, ///< 收到黑名单操作的相关通知
    GCMessageType_ReceivedRecallMessage       = 503, ///< 收到对方撤回消息
    GCMessageType_ReceivedMessageRead         = 504, ///< 收到对方消息已读通知

    
    GCMessageType_ReceivedGroupCreated        = 601, ///<收到进群通知
    GCMessageType_ReceivedGroupMemberAdd      = 602, ///<收到添加群成员通知
    GCMessageType_ReceivedGroupMemberRem      = 603, ///<收到移除群成员通知
    GCMessageType_ReceivedGroupDissovle       = 604, ///< 收到群解散通知
    GCMessageType_ReceivedGroupOwnerChange    = 605, ///< 收到群聊群主变化通知
    GCMessageType_ReceivedGroupMemberExit     = 606, ///<收到离开群聊通知
    GCMessageType_ReceivedGroupMemberJoin     = 607, ///<收到加入群聊通知
    GCMessageType_ReceivedGroupTouristsJoin   = 608, ///<收到游客加入群聊通知
    GCMessageType_ReceivedGroupTouristsExit   = 609, ///<收到游客离开群聊通知

    
    GCMessageType_System1000 = 1000 , ///< 小秘书系统消息，当前封禁、家族封禁
    GCMessageType_Assistant  = 1001 , ///< 活动助手
    ///<
    GCMessageType_OnlineBulletin  = 1002 , ///< 系统在线通告

    GCMessageType_ReceivedIntimacyUpdate = 2000, ///< 亲密度变化通知
    
    GCMessageType_MT_SetLinkAccount = 2100, ///< 完善联系账号
    
    ///<
    GCMessageType_RechargeSuccess = 3000, ///< 充值成功
    
    GCMessageType_PurchaseVipSuccess = 3001,      ///< 购买vip成功通知
    
    GCMessageType_RollChat = 4000, ///< 滚动聊天
    
    GCMessageType_System10000 = 10000, ///< 系统通知消息，不展示UI
    ///<
    GCMessageType_System10001 = 10001, ///< 系统通知消息，Rtc call tips消息，显示UI(弹窗样式)
    
    GCMessageType_System10002 = 10002, ///< 亲密度弹窗显示
    
    GCMessageType_System10003 = 10003, ///< 亲密度弹窗显示
    
    GCMessageType_AudioRoom = 70000, ///< 语聊房消息

    /*！ 客户端自定义消息类型 区间 【80000 - 90000) */
    GCMessageType_At          = 80100, ///< At消息
    GCMessageType_RtcAudio    = 80200, ///< 语音通话消息
    GCMessageType_RtcVideo    = 80201, ///< 视频通话消息
    
    GCMessageType_AudioEnergy = 80211, ///< 语音能量通话消息
    GCMessageType_VideoEnergy = 80212, ///< 视频能量通话消息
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

    GCMessageType_FamilyInvite   = 80300, ///< 家族邀请消息
    GCMessageType_PresentNobel   = 80400, ///< 赠送贵族消息
    GCMessageType_AirDrop        = 80500, ///< 空投消息
    GCMessageType_Moment         = 80600, ///< 动态转私信消息
    GCMessageType_Dice           = 80700, ///< 骰子消息
    GCMessageType_FingerGuessing = 80710, ///< 猜拳消息
    GCMessageType_InviteFriendJoinRoom = 80800, ///< 邀请好友加入家族语聊房消息
    GCMessageType_InviteFriendJoinPlayRoom = 80810, ///< 邀请好友加入娱乐语聊房消息

    GCMessageType_MomentNotify = 90000, ///< 动态相关通知
    GCMessageType_RtcNotify    = 90001, ///< 音视频相关通知
    GCMessageType_MineLookMe   = 90002, ///< 谁看过我
};


/// 提示消息类型 1000 + 为自己客户端定的type
typedef NS_ENUM(NSUInteger, GCSystemContentType){
    GCSystemContentType_Default = 0,            ///< 通用提示消息，展示纯文本，没有业务逻辑
    GCSystemContentType_Service = 1,            ///< 后端发送-位置不可变
    GCSystemContentType_RedpacketByRecive = 2,  ///<红包被领取通知 - 位置不可变
    GCSystemContentType_CoinBack = 3,           ///<发送金币消息提示 - 位置不可变
    GCSystemContentType_CoinReceiv = 4,         ///<接收金币消息提示 - 位置不可变
    GCSystemContentType_FamilyMute = 5,         ///<家族禁言 - 位置不可变
    GCSystemContentType_FamilyDisMute = 6,         ///<家族取消禁言 - 位置不可变
    GCSystemContentType_FamilyJobSet = 7,         ///<设置家族职位 - 位置不可变
    GCSystemContentType_FamilyJobRev = 8,         ///<取消家族职位 - 位置不可变
    GCSystemContentType_FamilyDiss = 9,         ///<家族解散 - 位置不可变
    GCSystemContentType_HeartBeat = 10,         ///<心动消息 - 位置不可变
    GCSystemContentType_Cupid = 11,             ///< 爱神提示(女号) - 位置不可变
    GCSystemContentType_FamilyAnn = 12,         ///< 家族公共 - 位置不可变
    GCSystemContentType_FamilyOut = 13,         ///< 家族踢人 - 位置不可变
    GCSystemContentType_JoinFamily = 14,        ///<家族进群 - 位置不可变
    GCSystemContentType_ExitFamily = 15,        ///<家族退群 - 位置不可变
    GCSystemContentType_CreateFamily = 16,        ///<创建家族成功 - 位置不可变
    GCSystemContentType_ApplySucFamily = 17,        ///<申请加入家族成功 - 位置不可变
    GCSystemContentType_TransferFamily = 18,        ///<转让族长 - 位置不可变
    GCSystemContentType_VisitorOutFamily = 19,        ///<游客被踢 - 位置不可变
    GCSystemContentType_VoiceSignFamily = 20,        ///<语音签名审核状态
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
    
    
    GCSystemContentType_WeChatMale_Intimacy = 38, /// 男的收到微信亲密度弹窗
    ///
    GCSystemContentType_WeChatFemale_Intimacy = 39, /// 女的收到微信亲密度弹窗
    
    
    GCSystemContentType_Recall = 1003,  ///< 撤回消息的提示
    ///<
    
    
    GCSystemContentType_ActivityGlobalNotice = 9000, ///< 活动飘屏通知
    GCSystemContentType_AccountBanned = 10000, ///< 收到被封禁
    GCSystemContentType_MsgReviewApprove = 10100, ///< 消息审核通过通知
    GCSystemContentType_MsgReviewDisapprove = 10101, ///< 消息审核不通过通知，消息违规
    GCSystemContentType_VoiceSignStatusChange = 10102, ///< 语音签名审核状态
    GCSystemContentType_TaskComplete = 10103, ///< 任务完成红包弹窗
    GCSystemContentType_ReplyCoinMessageIncomeNotification = 10110, ///< 回复金币消息的收益通知

    GCSystemContentType_CharmRankingListChange = 10200, ///< 魅力排行榜发生变化
    GCSystemContentType_VisortMuteChange = 10300, ///< 游客禁言开关通知
    GCSystemContentType_AirDropDone = 10400, ///< 空投消息被领取完通知
    ///<
    GCSystemContentType_imagefen_read = 20000, ///阅后即焚已读

    GCSystemContentType_MomentMsg = 1, ///< 动态新消息通知
    GCSystemContentType_MomentAttentionRedDot = 2, ///< 动态关注小红点通知

    ///
    GCSystemContentType_MatchSuccess = 1, ///< 速配成功
    GCSystemContentType_MatchTimeout = 2, ///< 速配超时


    /*！ 房间消息 【70000 - 80000) */
    GCSystemContentType_Room_Joined  = 70000, ///< 用户加入房间
    GCSystemContentType_Room_Offline  = 70010, ///< 用户掉线
    GCSystemContentType_Room_Online  = 70020, ///< 用户掉线重连
    GCSystemContentType_Room_Leave  = 70030, ///< 用户离开房间
    GCSystemContentType_Room_RemoveMember = 70040, ///< 用户被踢出房间
    GCSystemContentType_Room_OwnerChange  = 70100, ///< 房主变化
    GCSystemContentType_Room_OnMic  = 70200, ///< 有人上麦
    GCSystemContentType_Room_OffMic  = 70210, ///< 有人下麦
    GCSystemContentType_Room_SuspendedLeaveMic = 70220 ,///<暂离麦位
    GCSystemContentType_Room_BackMic     = 70221 ,///<回到麦位
    GCSystemContentType_Room_RejectBeGuest  = 70230, ///< 拒绝嘉宾位邀请(文案:用户昵称 拒绝了你的邀请)
    GCSystemContentType_Room_OnMicRequest  = 70240, ///< 收到麦位申请通知
    GCSystemContentType_Room_OnMicRequestOperation  = 70241, ///< 收到麦位申请处理通知
    GCSystemContentType_Room_MicMute  = 70300, ///< 麦位静音
    GCSystemContentType_Room_MicUnmute  = 70310, ///< 麦位取消静音
    GCSystemContentType_Room_MicLock  = 70400, ///< 麦位上锁
    GCSystemContentType_Room_MicUnlock  = 70410, ///< 麦位解锁
    GCSystemContentType_Room_OnMicInvitation = 70500, ///< 收到上麦邀请
    GCSystemContentType_Room_MicSwitch  = 70600, ///< 麦位移动
    GCSystemContentType_Room_InfoUpdate  = 71100, ///< 房间信息变化
    GCSystemContentType_Room_AddManager = 71200, ///< 娱乐房-添加管理员
    GCSystemContentType_Room_RemManager = 71201, ///< 娱乐房-移除管理员
    GCSystemContentType_Room_Share  = 72000, ///< 房间分享(邀请好友)
    GCSystemContentType_Room_Close  = 73000, ///< 房间关闭
    GCSystemContentType_Room_TopThree = 74000, ///< 送礼榜前三发生变化
    GCSystemContentType_Room_HotUpdate = 75000, ///< 更新房间热度
    GCSystemContentType_Room_HotClear = 75010, ///< 清空房间热度
    GCSystemContentType_Room_UnmatchedAnimation = 75032, ///< 配对失败动画通知
    
    GCSystemContentType_Room_TV = 75040,///<电视墙消息
    
    GCSystemContentType_AuctionRoom_progressChange = 75020,///<拍拍房流程变化
    GCSystemContentType_AuctionRoom_Bid      = 75021,///<拍拍房 -出价消息
    
    GCSystemContentType_MatchMakingRoom_progressChange = 75030, ///< 相亲房 - 流程变更
    GCSystemContentType_MatchMakingRoom_selectUser = 75031,///< 相亲房 - 选择心动用户
    GCSystemContentType_Room_SystemTip  = 79999, ///< 官方提示消息
    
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
    GCSystemContentLinkType_Record,         ///<跳转至收支记录列表
    GCSystemContentLinkType_TaskCenter,     ///<跳转至任务中心界面
    GCSystemContentLinkType_Recharge,       ///<跳转至充值界面
    GCSystemContentLinkType_Certification,  ///<跳转至真人认证界面
    GCSystemContentLinkType_Family,         ///<跳转至目标用户的家族详情
    GCSystemContentLinkType_Cupid,          ///<跳转至通用设置-爱神
    GCSystemContentLinkType_Income = 10,         ///<跳转至我的收益界面
    GCSystemContentLinkType_SilkBag,        ///<触击后随机发送一条系统预制的锦囊消息
    GCSystemContentLinkType_Paradrop,       ///<触击后打开此空投详情
    GCSystemContentLinkType_IntegralList,   ///<点击后，女的 积分清单， 男的金币清单
    GCSystemContentLinkType_FamilyApply,          ///<点击后，校验家族权限，通过后跳转家族加入申请页；不通过则toast提示“你当前没有权限审核”
    GCSystemContentLinkType_SendGift = 15,       ///<送礼物
    GCSystemContentLinkType_Appeal,         ///<去申诉
    GCSystemContentLinkType_Signin,        ///<点击签到
    GCSystemContentLinkType_Greet,          ///<点击欢迎后，发出一条文本消息，文本内容为“对方昵称欢迎欢迎！”
    GCSystemContentLinkType_FmilyList,      ///< 去家族列表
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
    GCSystemContentLinkType_Square = 31,      ///< 聊天广场
    GCSystemContentLinkType_FamilySetting = 32,      ///< 家族管理业
    GCSystemContentLinkType_FamilyChat = 33,      ///< 家族聊天
    GCSystemContentLinkType_ToUserDetailAndVoiceRtc = 34, ///< 跳转至对应的用户详情并发起语音通话
    GCSystemContentLinkType_Copy = 35, ///<  复制高亮文案
    GCSystemContentLinkType_JoninMyRoom = 36,///< 进入我的聊天室
    GCSystemContentLinkType_ReCreateMyRoom = 37, ///<重新创建语聊房
   // GCSystemContentLinkType_ReCreateMyRoom = 37, ///<重新创建语聊房
    GCSystemContentLinkType_FraudGuidelines = 38,// 防诈骗指南
    GCSystemContentLinkType_LinkInviteSetAccount = 39,// 邀请用户填写联系方式
    GCSystemContentLinkType_LinkInviteSendContactInfo = 40,// 邀请用户填写发送联系方式
    
    GCSystemContentLinkType_LinkTypeVip = 41,// 会员vip充值
    GCSystemContentLinkType_LinkTypeGift = 42 , // 礼物 ，不跳转（不处理）
    GCSystemContentLinkType_LinkTypeProp = 43, //宝箱 、道具
    
    
    GCSystemContentLinkType_SetAccostText = 44, ////去设置搭讪语
    
    GCSystemContentLinkType_SetVideoShow = 45, /// 去设置视频秀
    GCSystemContentLinkType_SetBeauty = 46, /// 去设置美颜
    GCSystemContentLinkType_SetPermissions = 47, /// 去设置权限
    
    GCSystemContentLinkType_GoIMHome = 48, /// 去聊天首页
    
    GCSystemContentLinkType_GoAppHome = 49, /// 去app首页
    
    GCSystemContentLinkType_GoBagDress = 50, /// 去去装扮
    ///
    
    GCSystemContentLinkType_GoCustomerService = 51, /// 客服
    ///
    GCSystemContentLinkType_UserManagementSpecial = 52, /// 用户管理规范
    
    GCSystemContentLinkType_wish = 56, /// 心愿单
    //
    GCSystemContentLinkType_shiwu = 57, /// 实物礼物
    ///本地
    GCSystemContentLinkType_Recall = 1000,          ///<撤回消息
};


/// 会话类型
typedef NS_ENUM(NSUInteger, GCConversationType){
    GCConversationTypeChat      = 1, ///< 单聊会话
    GCConversationTypeGroupChat = 2, ///< 群聊会话
    GCConversationTypeAudioRoom = 3, ///< 家族语聊房
    GCConversationTypePlayAudioRoom = 4, ///< 娱乐语聊房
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

typedef NS_ENUM(NSUInteger, GCRedPacketStatus) {
    GCRedPacketStatus_None = 0,
    GCRedPacketStatus_Normal,  ///< 正常，可领取
    GCRedPacketStatus_Done,    ///< 全部领完
    GCRedPacketStatus_Expired, ///< 已过期
    GCRedPacketStatus_Recived, ///< 此人已经领取 ，本地字段

};

typedef NS_ENUM(NSUInteger, GCRedPacketType) {
    GCRedPacketType_None = 0,
    GCRedPacketType_Single,///< 单人
    GCRedPacketType_Family,///< 家族
};

/// 空投消息状态
typedef NS_ENUM(NSUInteger, GCAirDropStatus) {
    GCAirDropStatusNone       = 0, ///< 初始值
    GCAirDropStatusUnreceived = 1, ///< 正常，未领取
    GCAirDropStatusDone       = 2, ///< 已抢光
    GCAirDropStatusExpired    = 3, ///< 已过期
    GCAirDropStatusReceived   = 4, ///< 已领取
};

/// 空投领取状态
typedef NS_ENUM(NSUInteger, GCAirdropRecordStatus) {
    GCAirdropRecordStatusNone       = 0, ///< 初始值
    GCAirdropRecordStatusNormal = 1, ///< 正常，可领取
    GCAirdropRecordStatusDone       = 2, ///< 已领完
    GCAirdropRecordStatusExpired    = 3, ///< 已过期
    GCAirdropRecordStatusReceived = 4, ///< 已领取过
};

typedef NS_ENUM(NSUInteger, GCMessageSource) {
    GCMessageSource_None,
    GCMessageSource_Cupid, ///< 爱神消息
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
 * 1.语音通话 2.视频通话 3.语音速配 11.语音能量通话 12.视频能量通话
 */
typedef NS_ENUM(NSUInteger, GCCallType) {
    GCCallTypeNone       = 0, ///< 没有在通话
    GCCallTypeAudio      = 1, ///< 语音通话
    GCCallTypeVideo      = 2, ///< 视频通话
    GCCallTypeAudioMatch = 3, ///< 语音速配
    GCCallTypeVideoMatch = 4, ///< 视频速配
    GCCallTypeAudioEnergy = 11, ///< 语音能量通话
    GCCallTypeVideoEnergy = 12, ///< 视频能量通话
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

/// 用户类型
typedef NS_ENUM(NSUInteger, GCUserType) {
    GCUserTypeNone     = 0,  ///< 未知
    GCUserTypeNormal = 1,  ///< 普通账号
    GCUserTypeMember = 30, ///< 陪聊，代表是星级下属
    GCUserTypeAnchor = 40, ///< 主播
    GCUserTypeLeader   = 50, ///< 公会长，代表是星级团队长
    GCUserTypeSuper    = 100,///< 超级账号(啥都免费)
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

typedef NS_ENUM(NSUInteger, GCWalletStatus) {
    GCWalletStatus_None,///<
    GCWalletStatus_Normal,///< 正常
    GCWalletStatus_Freeze,///<冻结
};

///对用户功能操作，搭讪、关注、@ 他 、 送礼。。。。。
typedef NS_ENUM(NSUInteger, GCUserInfoFuncType) {
    GCUserInfoFuncType_None = 0,
    GCUserInfoFuncType_At,              ///<@TA
    GCUserInfoFuncType_Accost,          ///<搭讪
    GCUserInfoFuncType_Attention,       ///<关注
    GCUserInfoFuncType_SendGift,        ///<送礼
    GCUserInfoFuncType_Chat,            ///<私信
    GCUserInfoFuncType_InviteUpMic,     ///<邀请上麦
    GCUserInfoFuncType_DnMic,           ///<下麦
    GCUserInfoFuncType_CloseMic,        ///<闭麦
    GCUserInfoFuncType_KickoutAudioRoom,///<踢出语聊房
    GCUserInfoFuncType_Mute,            ///<禁言
    GCUserInfoFuncType_unMute,          ///<取消禁言
    GCUserInfoFuncType_KickoutFamily,   ///<踢出家族
    GCUserInfoFuncType_InviteSpecialGuest, ///<邀请成为嘉宾
    GCUserInfoFuncType_DnSpecialGuest,     ///<下嘉宾
};


///MARK: 申诉
typedef NS_ENUM(NSUInteger, GCAppealType) {
    GCAppealType_None,
    GCAppealType_User, ///<用户申诉
    GCAppealType_Famil,///< 家族申诉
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
    GCLoginType_Wechat     = 2, ///< 微信登录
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

/// 家族状态
typedef NS_ENUM(NSInteger, GCFamilyStatus){
    
    GCFamilyStatusDisband = -2, ///<解散
    GCFamilyStatusFreeze =  -1, ///<冻结

    GCFamilyStatusNone = 0, ///< 无
    GCFamilyStatusNormal = 1,   ///< // 正常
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
    GCGiveGiftTypeGroup, //家族送礼
};

//礼物背包类型
typedef NS_ENUM(NSUInteger, GCGiftType) {
    GCGiftTypeNone,
    GCGiftTypeNormal,       ///<普通
    GCGiftTypeBindBox,     ///<盲盒
    GCGiftTypeNoble,     ///<贵族
    GCGiftTypeShiti = 7,     ///<实物
};

//礼物背包类型
typedef NS_ENUM(NSUInteger, GCGiftBagType) {
    GCGiftBagTypeNone,
    GCGiftBagTypeAll,       ///<全部
    GCGiftBagTypeNoble,     ///<贵族(废弃)
    GCGiftBagTypeChat,      ///<聊天
    GCGiftBagTypeFamily,    ///<家族
    GCGiftBagTypeShiti = 7,    ///<实物
    GCGiftBagTypeNobleSingle = 13,///<单聊贵族礼物
    GCGiftBagTypeNobleGroup = 14, ///<群聊贵族礼物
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
    //还有一个3，真的很离谱
};

#pragma mark - 家族

typedef NS_ENUM(NSUInteger, GCFamilyUpdateType) {
    GCFamilyUpdateType_none = 0,
    GCFamilyUpdateType_name = 1,        ///< 名称
    GCFamilyUpdateType_manifesto = 2,   ///< 宣言
    GCFamilyUpdateType_avatar = 3,      ///< 头像
    GCFamilyUpdateType_ann = 4,         ///< 公告
    GCFamilyUpdateType_joinCondition = 5,///< 加入条件,value=JSON(FamilyJoinCondition)/""
    GCFamilyUpdateType_public = 6,      ///< 设置公开,value=1/0
    GCFamilyUpdateType_visitorMute = 7,  ///< 游客禁言, value=1/0
    GCFamilyUpdateType_topMsg = 8,      ///< 置顶家族消息
    GCFamilyUpdateType_audit = 9,       ///< 加入审核
    GCFamilyUpdateType_notDisturb = 10, ///< 开启免打扰
    GCFamilyUpdateType_anyone = 11,     ///< 任何人都能申请
    GCFamilyUpdateType_createRoom = 12, ///<创建语聊房权限
};

/// 创建语聊房间权限
typedef NS_ENUM(NSUInteger, GCFamilyCreateAudioRoomPermissType) {
    GCFamilyCreateAudioRoomPermissType_None,
    GCFamilyCreateAudioRoomPermissType_Anyone, /// 全部成员
    GCFamilyCreateAudioRoomPermissType_Elder, /// 长老以上
    GCFamilyCreateAudioRoomPermissType_patriarch,/// 族长 和 副族长
};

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
    GCSettingChargeTypeZhineng, //智能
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

///贵族设置
typedef NS_ENUM(NSInteger,GCSettingNobleType)
{
    GCSettingNobleTypeNone, ///< 无
    GCSettingNobleTypeHideDistance, //隐藏距离
    GCSettingNobleTypeHideVisit, //隐身访问
    GCSettingNobleTypeHideRank, //隐藏排行榜
    GCSettingNobleTypeHideInFamily, //隐身进入家族
    GCSettingNobleTypeHideLiveRank, //房间排行榜匿名
    GCSettingNobleTypeHideGuardRank, //守护者榜单隐身
   
   
};

///隐私设置
typedef NS_ENUM(NSInteger,GCSettingPrivacyType)
{
    GCSettingPrivacyTypeNone, ///< 无
    GCSettingPrivacyTypeHideGuardAngel, //隐藏守护天使
    GCSettingPrivacyTypeHideGuardUser, //隐藏守护者
    GCSettingPrivacyTypeHideWealth, //隐藏土豪与魅力值
    GCSettingPrivacyTypeHideMedal, //隐藏勋章
    GCSettingPrivacyTypeHideGift, //隐藏礼物墙
    GCSettingPrivacyTypeHideDistance, //隐藏距离
    GCSettingPrivacyTypeHideRoam, //漫游位置开关 7
   
};

///通用设置
typedef NS_ENUM(NSInteger,GCSettingCommonType)
{
    GCSettingCommonTypeNone, ///< 无
    GCSettingCommonTypeCupid, //爱神牵线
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
    GCRechargeMethodTypeAli, //zfb
    GCRechargeMethodTypeIap, //内购
    GCRechargeMethodTypeWX, //微信
};


///成员列表排序
typedef NS_ENUM(NSInteger,GCFamilyMemberRankType)
{
    GCFamilyMemberRankTypeNone,
    GCFamilyMemberRankTypeDayPre, // 日威望
    GCFamilyMemberRankTypeTotalPre, // 总威望
};

///家族申请状态
typedef NS_ENUM(NSInteger,GCFamilyApplyStatus)
{
    GCFamilyApplyStatusNone,
    GCFamilyApplyStatusApply, ///<申请中
    GCFamilyApplyStatusAccept, ///<接受
    GCFamilyApplyStatusRefuse, ///<拒绝 （忽略）
};

///家族进入红包状态
typedef NS_ENUM(NSInteger,GCFamilyJoinRewardStatus)
{
    GCFamilyJoinRewardStatusNone,
    GCFamilyJoinRewardStatusOpen, ///<开启中
    GCFamilyJoinRewardStatusClose, ///<关闭
};

/// 家族成员禁言状态
typedef NS_ENUM(NSInteger,GCFamilyMemberMuteType)
{
    GCFamilyMemberMuteTypeNone,
    GCFamilyMemberMuteTypeNormal, //正常
    GCFamilyMemberMuteTypeMute, //禁言
};

///家族角色
typedef NS_ENUM(NSInteger,GCFamilyMemberRoleType)
{
    GCFamilyMemberRoleTypeTourist = 0, //游客
    GCFamilyMemberRoleTypeNormal = 1,  //普通成员
    GCFamilyMemberRoleTypeLeader = 100,  ///<族长
    GCFamilyMemberRoleTypeDeputyLeader = 90,    ///<副族长
    GCFamilyMemberRoleTypeElder = 80,        ///<长老

};

typedef NS_ENUM(NSInteger,GCFamilyListType)
{
    GCFamilyListTypeNone,
    GCFamilyListTypeSameCity, //同城
    GCFamilyListTypeNearby, //附近
    GCFamilyListTypeDayRank, //日榜
    GCFamilyListTypeWeekRank, //周榜
};

typedef NS_OPTIONS(NSUInteger, GCGetSettingType) {

    GCGetSettingTypeCharge    = 1 << 0, //收费设置
    GCGetSettingTypeBeauty  = 1 << 1, //美颜设置
    GCGetSettingTypeNoble = 1 << 2, //贵族设置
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
    GCReportTargetTypeFamily = 3,// 家族
    GCReportTargetTypeMoment = 4,// 动态
    GCReportTargetTypeComment = 5,// 动态评论
    GCReportTargetTypeFamilyMsg = 6,// 家族消息
};

/// 举报中心列表类型
typedef NS_ENUM(NSUInteger, GCReportCenterItemType) {
    GCReportCenterItemTypeMine = 1,// 我举报的
    GCReportCenterItemTypeByOthers = 2,// 被人举报
};


#pragma mark -- 守护
typedef NS_ENUM(NSUInteger, GCGuardianType) {
    GCGuardianTypeNone = 0,// 未曾处理过
    GCGuardianTypeGuardMe = 1,// 守护我的
    GCGuardianTypeMyGuardian = 2,// 我守护的

};


//榜单类型
typedef NS_ENUM(NSInteger,GCRankingType)
{
    GCRankingTypeNone,
    GCRankingTypeLove = 1, //恩爱榜
    GCRankingTypeGod, //女神榜
    GCRankingTypeWealth, //富豪榜
    GCRankingTypeIdo, //男神榜
    GCRankingTypeFamily, //家族榜
    GCRankingTypeCharm, //魅力榜
    GCRankingTypeVoice,  //天籁榜
};

//榜单二级类型
typedef NS_ENUM(NSInteger,GCRankingSecTabType)
{
    GCRankingSecTabTypeNone,
    GCRankingSecTabTypeDay = 1, //日榜单
    GCRankingSecTabTypeSameCity = 2, //同城
    GCRankingSecTabTypeNewRankingFamily = 3, //新晋家族
    GCRankingSecTabTypeWeek = 4, //周榜
    GCRankingSecTabTypeTotal = 5, //总榜
};

// 协议类型 1:关于app 2:用户协议 3:隐私条款 4:用户管理规范 5:充值协议 6:会员开通协议 7:提现协议 8:防诈骗 9:解禁承诺书
typedef NS_ENUM(NSInteger,GCAppProtocalType)
{
    GCAppProtocalTypeAbout = 1, //关于
    GCAppProtocalTypeUserPolicy = 2, //用户协议
    GCAppProtocalTypeSecretPolicy = 3, //隐私协议
    
    GCAppProtocalTypeUserRule = 4, //用户管理规范
    GCAppProtocalTypeRechagePolicy = 5, //充值协议
    GCAppProtocalTypeNoblePolicy = 6, //会员开通协议
    GCAppProtocalTypeExchangePolicy = 7, //提现协议
    GCAppProtocalTypeAntiFraud = 8, //防诈骗
    GCAppProtocalTypeBiden = 9, //解禁承诺书
    GCAppProtocalTypeAudioRoom = 10, //语聊房使用协议
    
    GCAppProtocalTypeWeChatShareUse = 13,
};

/// 获取banner运营位的类型
typedef NS_ENUM(NSInteger,GCBannerType) {
    GCBannerType_none   = 0,
    GCBannerType_index  = 1, ///< 首页banner
    GCBannerType_family = 2, ///< 家族页banner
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
    GCAlerterId_OutFamily,///被踢出或者群解散
    GCAlerterId_BalanceNotEnough, ///< 余额不足弹窗
    GCAlerterId_RoomSetting, ///< 房间设置弹窗
    GCAlerterId_RoomUser, ///< 房间用户信息弹窗
    GCAlerterId_RoomListVC, ///< 语聊房列表控制器弹窗
    GCAlerterId_RoomInfo, ///< 房间信息弹窗
    GCAlerterId_RoomBackground, ///< 房间背景选择弹窗
    GCAlerterId_RoomOnMicInvitation, ///< 房间邀请上麦弹窗
    GCAlerterId_RoomRtcBusyTip, ///< 正在语聊房进入通话或正在通话进入语聊房的弹窗
    GCAlerterId_RtcIllegallyTip, ///< 音视频违规提示弹窗
    GCAlerterId_RtcIllegallyEnd, ///< 音视频违规挂断弹窗
    GCAlerterId_RecommendVideo, ///< 视频推荐弹窗
    GCAlerterId_SendGift, ///<礼物面板弹窗
    
    GCAlerterId_PlayRoomStyle, ///< 娱乐房房间类型弹窗
    GCAlerterId_PlayRoomInfoSetting, ///< 娱乐房房间设置弹窗
    GCAlerterId_AuctionedRelationListVC, ///< 娱乐房拍下关系列表控制器弹窗
    GCAlerterId_PlayRoomAddAdmin, ///< 娱乐房添加管理员弹窗
    GCAlerterId_PlayRoomAddAdminListVC, ///< 娱乐房管理员列表控制器弹窗
    GCAlerterId_RoomBeGuestInvitation, ///< 拍拍房邀请成为嘉宾弹窗
    GCAlerterId_PlayRoomsetBasePrice, ///< 娱乐房 拍拍房设置底价

    GCAlerterId_AuthDevice, ///< 设备指纹认证弹窗
    
    GCAlerterId_VipDetail, ///< vip 详情弹窗
    ///<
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
    GCAlerterCategoryAudioRoom, ///< 语聊房弹窗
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
    GCAlerterLevel_RoomClose = 9000, ///< 房间被关闭弹窗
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
    GCViewLevel_AudioRoomSetting = 100, ///< 语聊房设置弹窗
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
    GCChatViewLevel_OpenRedPacket = 100300,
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
    GCUserDetailFromTypeGroupChat, //群聊详情
    GCUserDetailFromTypeFriendList, //好友列表
    
    GCUserDetailFromTypeFamilyList, //家族列表
    GCUserDetailFromTypeFamilyDetail, //家族详情
    GCUserDetailFromTypeFamilyMemberList, //家族成员列表
    
    GCUserDetailFromTypeGuardRank, //他人守护榜
    GCUserDetailFromTypeAirDropDetail, //空投详情页
    GCUserDetailFromTypeInteractionVideo, ///< 互动交友视频列表
    GCUserDetailFromTypeRecommendVideo, ///< 视频推荐弹窗
    
    GCUserDetailFromTypeLinkInviteSetAccount, ///< 从聊天界面点击设置微信号链接进入

    GCUserDetailFromTypeLinkVideoListShow,///< 从VideoListShow View进去
};

//事件上报类型
typedef NS_ENUM(NSInteger,GCEventType)
{
    GCEventType_none=0,
    
    GCEventType_visit_moment=1, //游览动态

    GCEventType_repost_moment=2, //转发动态

    GCEventType_task_square=200, // 聊天广场互动(任务)

    GCEventType_task_private_msg=201, // 私信美女(任务)

    GCEventType_task_man_registerSuc =202, // 男性注册成功任务(任务)

    GCEventType_call_audio_busy=1001, //语音通话-对方忙碌 (targetId 传对方 id)

    GCEventType_call_video_busy=1002, //视频通话-对方忙碌 (targetId 传对方 id)
    
    GCEventType_cupid_match = 1303 , //定时上报爱神匹配，socket认证成功后间隔，断开后重置时间
    GCEventType_create_conversation = 2001, //创建会话

};

#pragma mark - 分享token类型
typedef NS_ENUM(NSUInteger, GCShareTokenType) {
    GCShareTokenTypeNone,
    GCShareTokenTypeUser = 1,   // 分享用户
    GCShareTokenTypeFamily = 2, // 分享家族
    GCShareTokenTypeMoment = 3, // 分享动态
};


#pragma mark - 贵族
/// 贵族等级
typedef NS_ENUM(NSUInteger, GCNobelLevel) {
    GCNobelLevelKnight   = 1, ///< 骑士
    GCNobelLevelViscount = 2, ///< 子爵
    GCNobelLevelEarl     = 3, ///< 伯爵
    GCNobelLevelMarquess = 4, ///< 侯爵
    GCNobelLevelDuke     = 5, ///< 公爵
    GCNobelLevelKing     = 6, ///< 国王
};

#pragma mark - 活动
/// 活动类型
typedef NS_ENUM(NSUInteger, GCActivityJumpType) {
    GCActivityJumpTypeNone,     //无，请求时传None返回所有类型
    GCActivityJumpTypeHtml,     //html
    GCActivityJumpTypeActivity, //对应chatbar里面显示活动类型
};

#pragma mark - 热聊任务-能量合成
/// 能量变动类型
typedef NS_ENUM(NSUInteger, GCEnergyChangeType) {
    GCEnergyChangeTypeNone = 0,     //无
    GCEnergyChangeTypeSynthesis = 1001,     //合成
    GCEnergyChangeTypeGuard = 2001, //守护
    GCEnergyChangeTypeVoiceCall = 2002, //语音通话
    GCEnergyChangeTypeVideoCall = 2003, //视频通话
    
};


#pragma mark - 语聊房
/// 娱乐房tab类型
typedef NS_ENUM(NSUInteger, GCRoomTabType) {
    GCRoomTabTypeNone,
    GCRoomTabTypeElite = 1,      ///< 热门
    GCRoomTabTypeAuction = 2,    ///< 拍卖
    GCRoomTabTypeMatchMaking = 3, ///< 相亲
};

/// 房间模式
typedef NS_ENUM(NSUInteger, GCRoomMode) {
    GCRoomModeFamily      = 0, ///< 家族语聊房
    GCRoomModeAuction     = 2, ///< 拍拍房
    GCRoomModeMatchMaking = 3, ///< 相亲房
};

/// 房间模式
typedef NS_ENUM(NSUInteger, GCRoomType) {
    GCRoomType_None         = 0, ///< 家族语聊房
    GCRoomType_PlayRoom     = 1, ///< 娱乐房
    GCRoomType_FamilyRoom   = 2, ///< 家族临时房
};


/// 房间状态
typedef NS_ENUM(NSUInteger, GCRoomStatus) {
    GCRoomStatusNone     = 0, ///< 未申请
    GCRoomStatusNormal   = 1, ///< 正常(审核通过)
    GCRoomStatusInReview = 2, ///< 审核中
    GCRoomStatusBan      = 11,///< 封禁中
};

/// 拍拍房流程状态
typedef NS_ENUM(NSUInteger, GCRoomAuctionStatus) {
    GCRoomAuctionStatusNone = 0, ///
    GCRoomAuctionStatusPrepare, ///< 准备中
    GCRoomAuctionStatusStart,   ///< 拍卖中
    GCRoomAuctionStatusDone,    ///< 拍卖完成/关系见证
};

/// 相亲房流程状态
typedef NS_ENUM(NSUInteger, GCRoomMatchMakingStatus) {
    GCRoomMatchMakingStatusPrepare      = 0, ///< 准备中
    GCRoomMatchMakingStatusIntroduction = 1, ///< 自我介绍
    GCRoomMatchMakingStatusMatching     = 2, ///< 心动选择
    GCRoomMatchMakingStatusMatched      = 3, ///< 心动公布
    GCRoomMatchMakingStatusDating       = 4, ///< 心动约会
};

/// 房间权限
typedef NS_ENUM(NSUInteger, GCRoomPermission) {
    GCRoomPermissionNone = 0, ///< 无
    GCRoomPermissionOpen = 1, ///< 公开
    GCRoomPermissionFamily = 2, ///< 家族语聊房 - 仅家族成员可进
    GCRoomPermissionOnlyLink = 2, ///< 娱乐语聊房 - 仅通过分享链接
};

/// 娱乐房麦克风权限
typedef NS_ENUM(NSUInteger, GCRoomMicPermission) {
    GCRoomMicPermissionNone = 0, ///< 无
    GCRoomMicPermissionFree = 1, ///< 自由上麦
    GCRoomMicPermissionNotFree = 2, ///< 非自由上麦
};

/// 房间信息类型
typedef NS_ENUM(NSUInteger, GCRoomInfoType) {
    GCRoomInfoTypeNone              = 0, ///< 无
    GCRoomInfoTypeName              = 1, ///< 房间名称
    GCRoomInfoTypeBackgroundImageId = 2, ///< 房间背景图片
    GCRoomInfoTypeAnnouncement      = 3, ///< 房间公告
    GCRoomInfoTypePermission        = 4, ///< 房间权限
    GCRoomInfoTypeOnMicFree         = 5, ///< 自由上麦
    GCRoomInfoTypeMode              = 6, ///< 房间模式
};

/// 离开房间的方式
typedef NS_ENUM(NSUInteger, GCLeaveRoomOption) {
    GCLeaveRoomOptionDefault, ///< 离开声网和服务器房间
    GCLeaveRoomOptionEngineRoom, ///< 只离开声网房间，不离开服务器房间
    GCLeaveRoomOptionServiceRoom, /// 只离开服务器房间，不离开声网房间
};

/// 房间角色
typedef NS_ENUM(NSUInteger, GCFamilyRoomRole) {
    GCFamilyRoomRoleBroadcaster = 1, ///< 麦上主播，可拉流;推流
    GCFamilyRoomRoleAudience    = 2, ///< 麦下观众，只能拉流;不能推流
    GCFamilyRoomRoleOwner       = 3, ///< 房主，可拉流;推流
};

/// 房间角色
typedef NS_ENUM(NSUInteger, GCRoomRole) {
    GCRoomRoleMember = 0,    ///< 普通成员
    GCRoomRoleAdmin  = 100,  ///< 管理员，可拉流;推流
    GCRoomRoleOwner  = 1000, ///< 房主，可拉流;推流
//    GCRoomRoleBroadcaster = 1, ///< 麦上主播，可拉流;推流
//    GCRoomRoleAudience    = 2, ///< 麦下观众，只能拉流;不能推流
//    GCRoomRoleOwner       = 3, ///< 房主，可拉流;推流
//    GCRoomRoleAdmin       = 4, ///< 管理员，可拉流;推流
};

/// 上麦申请表操作类型
typedef NS_ENUM(NSUInteger, GCRoomOnMicApplyOp) {
    GCRoomOnMicApplyOpNone   = 0, ///< 无
    GCRoomOnMicApplyOpAgree  = 1, ///< 同意
    GCRoomOnMicApplyOpReject = 2, ///< 拒绝
    GCRoomOnMicApplyOpCancel = 3, ///< 取消
};


#pragma mark - 真人认证/实名认证
///
typedef NS_ENUM(NSUInteger, GCCreateAuthType) {
    GCCreateAuthTypeNone              = 0, ///< 无
    GCCreateAuthTypeFamily              = 1, ///< 创建家族认证
    GCCreateAuthTypeChat = 2, ///< 创建聊天室认证
    GCCreateAuthTypeAudioRoom      = 3, ///< 创建语聊房认证
    GCCreateAuthTypeVideoRecommend = 4, ///< 申请上视频推荐
};

/// 调用阿里云人脸识别的类型
typedef NS_ENUM(NSUInteger, GCAliyunAuthType) {
    GCAliyunAuthTypeReal, ///< 实名认证
    GCAliyunAuthTypeDevice, ///< 设备指纹弹窗的真人认证
};


#pragma mark - 互动交友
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
    GCMineHelpTypeAirdrop,       ///<空投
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
    GCWebUrlTypeFamily,       ///<分享链接地址家族
    GCWebUrlTypeUser,       ///<分享链接地址用户
    GCWebUrlTypeNotifyGuide,   ///打开通知帮助文档
    GCWebUrlTypeIntimacyDesc,///打开亲密度说明页
    ///
    GCWebUrlTypeTVList,/// tv List
    GCWebUrlTypeActiveData,  // 打开活跃数据
    
    GCWebUrlTypeIncomeData, // 收益数据
    GCWebUrlTypeWish, // 心愿单
    
//    giftHouse  giftRankings  burnAfterReading
    giftHouse,//
    giftRankings,
    burnAfterReading,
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
    GCChatGiftViewCloumnType_Shiti,///<实物
    GCChatGiftViewCloumnType_Noble,///<vip
    GCChatGiftViewCloumnType_Bag,///<背包
    
};
#endif /* GCDefines_Enum_h */
