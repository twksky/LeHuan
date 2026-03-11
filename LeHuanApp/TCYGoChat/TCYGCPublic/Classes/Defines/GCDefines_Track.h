//
//  GCDefines_Track.h
//  Pods
//
//  Created by alfie on 2022/1/6.
//
//  埋点事件定义
//  埋点文档地址：https://docs.qq.com/sheet/DUklmSG54RkltS2Vt?tab=o3ocmi&ADTAG=CLIENT.QQ.5845_.0&ADPUBNO=27178%2540&groupUin=l4WXPLhHIpcU4hswdCgtsg%253D%253D&ADUIN=5185206&ADSESSION=1645146852&tdsourcetag=s_macqq_aiomsg
#ifndef GCDefines_Track_h
#define GCDefines_Track_h

#pragma mark - 通用属性名定义
/// 按钮名称
static NSString * const GCTrackAttribute_ButtonName = @"button_name";
/// 按钮名称
static NSString * const GCTrackAttribute_CellName = @"cell_name";
/// 按钮名称
static NSString * const GCTrackAttribute_ListName = @"list_name";
/// 按钮名称
static NSString * const GCTrackAttribute_MissionName = @"mission_name";

/// 模块名词
static NSString * const GCTrackAttribute_ModuleName = @"module_name";

/// 前向业务渠道
static NSString * const GCTrackAttribute_FrontSource = @"front_source";

/// 标识名
static NSString * const GCTrackAttribute_TagName = @"tag_name";

/// 活动名
static NSString * const GCTrackAttribute_ActivityName = @"activity_name";
/// 是否成功
static NSString * const GCTrackAttribute_IsSuccess = @"is_success";

#pragma mark - 消息

///消息顶部tab点击
static NSString * const GCTrack_qxapp_Message_tab_click = @"qxapp_Message_tab_click";

///消息列表点击预置项
static NSString * const GCTrack_qxapp_Message_module_click_default = @"qxapp_Message_module_click_default";

///消息列表点击预置项
static NSString * const GCTrack_qxapp_Message_list_click = @"qxapp_Message_list_click";

/**
 * 消息详情点击亲密度详情、消息详情点击短音频切换 \聊天页面-charBar-点击音视频通话 各种按钮点击
 * 消息详情点击展开、关闭展开按钮
 * 消息详情点击家族邀请、守护他、赠送贵族按钮
 * 点击亲密度弹窗内的甜蜜互动入口、点击甜蜜互动任务气泡
 */
static NSString * const GCTrack_qxapp_MessageDetail_button_click = @"qxapp_MessageDetail_button_click";
static NSString * const GCTrack_wish_MessageDetail_button_click = @"wish_MessageDetail_button_click";

///消息内tips点击tip结构内的超链接
static NSString * const GCTrack_qxapp_MessageDetail_module_click_tips = @"qxapp_MessageDetail_module_click_tips";

///消息详情点击消息内容
static NSString * const GCTrack_qxapp_MessageDetail_messagecontent_click = @"qxapp_MessageDetail_messagecontent_click";

///消息详情点击礼物后出现礼物弹窗、单聊红包模块的展示
static NSString * const GCTrack_qxapp_MessageDetail_module_show = @"qxapp_MessageDetail_module_show";

///创建会话、自己发的消息
static NSString * const GCTrack_qxapp_MessageDetail_module_exposure = @"qxapp_MessageCreate_module_exposure";

///创建会话 、第一条对方发的消息
static NSString * const GCTrack_qxapp_TargetMessageCreate_module_exposure = @"qxapp_TargetMessageCreate_module_exposure";

/// 通话页list点击
static NSString * const GCTrack_qxapp_PhoneCall_list_click = @"qxapp_PhoneCall_list_click";

///点击活动助手内容
static NSString * const GCTrack_qxapp_SystemMessage_list_click = @"qxapp_SystemMessage_list_click";


#pragma mark - 群聊
/**
 群聊消息详情点击短音频切换
 群聊消息详情点击相册选
 群聊消息详情点击发送群红包
 群聊消息详情点击礼物
 群聊消息详情点击表情
 群聊消息详情点击文本框
 群聊消息详情点击置顶按钮
 群聊消息详情点击头像弹窗内的按钮
 消息详情点击礼物弹窗内的继续送礼物
 群聊消息详情点击开红包按钮
 群聊里点击展开更多的按钮
 群聊里点击空投
 */
static NSString * const GCTrack_qxapp_GroupMessageDetail_button_click = @"qxapp_GroupMessageDetail_button_click";

/**
 群聊里点击更多菜单中的各种入口
 */
static NSString * const GCTrack_qxapp_GroupMessageDetail_button_click_More = @"qxapp_GroupMessageDetail_button_click_more";


/// 群聊消息内tips点击tip结构内的超链接
static NSString * const GCTrack_qxapp_GroupMessageDetail_module_click_tips = @"qxapp_GroupMessageDetail_module_click_tips";
/**
 消息详情点击消息内容
 */
static NSString * const GCTrack_qxapp_GroupMessageDetail_messagecontent_click = @"qxapp_GroupMessageDetail_messagecontent_click";

/// 群聊里点击运营位
static NSString * const GCTrack_qxapp_GroupMessageDetail_Banner_Click = @"qxapp_GroupMessageDetail_banner_click";

/**
 消息详情点击礼物后出现礼物弹窗
 群聊消息详情点击用户头像后出现弹窗
 */
static NSString * const GCTrack_qxapp_GroupMessageDetail_module_show = @"qxapp_GroupMessageDetail_module_show";



/// 家族点击
static NSString * const GCTrackAction_Family_Click = @"qxapp_Group_button_click";
/// 家族列表点击
static NSString * const GCTrackAction_Family_List = @"qxapp_Group_list_click";

/// 家族详情
static NSString * const GCTrackAction_Family_Detail = @"qxapp_GroupDetail_button_click";

/// 聊天广场列表
static NSString * const GCTrackAction_ChatSquare_List = @"qxapp_Chatsquare_list_click";

/// 聊天广场
static NSString * const GCTrackAction_ChatSquare = @"qxapp_Chatsquare_button_click";




#pragma mark - 个人中心
///个人中心点击资料页
static NSString * const GCTrack_qxapp_Center_button_click = @"qxapp_Center_button_click";


#pragma mark - 充值
/// 余额不足弹窗
/// 拍拍房间页余额不足的弹窗展示
/// 相亲交友房间页余额不足的弹窗展示
static NSString * const GCTrackAction_NoEnoughMoney = @"qxapp_NoEnoughMoney_page_show";

/// 充值列表
static NSString * const GCTrackAction_Recharge_List = @"qxapp_ChargeMoney_list_click";
/// 充值事件
static NSString * const GCTrackAction_Recharge = @"qxapp_ChargeMoney_button_click";

/// 收益
static NSString * const GCTrackAction_Income = @"qxapp_EarnMoney_button_click";

/// 任务
static NSString * const GCTrackAction_Task = @"qxapp_Mission_button_click";

/// 认证
static NSString * const GCTrackAction_AuthPage = @"qxapp_Identify_page_show";

/// 认证响应
static NSString * const GCTrackAction_Auth = @"qxapp_Identify_button_click";

/// 用户详情
static NSString * const GCTrackAction_UserDetailPage = @"qxapp_UserDetail_page_show";

/// 用户详情banner滚动
static NSString * const GCTrackAction_UserDetailBanner = @"qxapp_UserDetail_picbanner_slide";

/// 用户详情响应事件
static NSString * const GCTrackAction_UserDetail = @"qxapp_UserDetail_button_click";


#pragma mark - 动态

///点击动态tab入口切换
static NSString * const GCTrack_qxapp_SNS_tab_click = @"qxapp_SNS_tab_click";
///点击动态通知入口
static NSString * const GCTrack_qxapp_SNS_button_click_tips = @"qxapp_SNS_button_click_tips";
///动态列表点击事件
static NSString * const GCTrack_qxapp_SNS_button_click = @"qxapp_SNS_button_click";
///动态详情点击事件
static NSString * const GCTrack_qxapp_SNSDetail_button_click = @"qxapp_SNSDetail_button_click";
///动态预览图和视频页面点击事件
static NSString * const GCTrack_qxapp_SNSContentDetail_button_click = @"qxapp_SNSContentDetail_button_click";
///动态列表模块点击事件
static NSString * const GCTrack_qxapp_SNS_module_click = @"qxapp_SNS_module_click";
///动态详情模块点击事件
static NSString * const GCTrack_qxapp_SNSDetail_module_click = @"qxapp_SNSDetail_module_click";
///动态列表跳转详情点击事件
static NSString * const GCTrack_qxapp_SNS_list_click = @"qxapp_SNS_list_click";
///动态详情输入评论
static NSString * const GCTrack_qxapp_SNSDetail_textInput_activate = @"qxapp_SNSDetail_textinput_activate";
#pragma mark - 首页

/// 在首页停留时长
static NSString * const GCTrack_qxapp_Discovery_page_tp = @"qxapp_Discovery_page_tp";
/*
 * 首页按钮点击语音速配
   首页按钮点击排行榜
   首页按钮点击查询条件
   首页按钮点击任务中心入口
   首页按钮点击搭讪
   首页按钮点击搭讪
 */
static NSString * const GCTrack_qxapp_Discovery_button_click = @"qxapp_Discovery_button_click";
/// 首页按钮点击电视墙模块内的热区
static NSString * const GCTrack_qxapp_Discovery_module_click_TVcell = @"qxapp_Discovery_module_click_TVcell";

/// 首页推荐list点击
static NSString * const GCTrack_qxapp_Discovery_list_click = @"qxapp_Discovery_list_click";

#pragma mark - 谁看过我
/*
 * 点击确认开通按钮
   点击私信或者搭讪
 */
static NSString * const GCTrack_qxapp_Footprint_button_click = @"qxapp_Footprint_button_click";

/// 点击确认开通按钮
static NSString * const GCTrack_qxapp_Footprint_list_click = @"qxapp_Footprint_list_click";

#pragma mark - 礼物
///单聊礼物按钮点击、单聊礼物按钮连击
static NSString * const GCTrack_qxapp_GiftMenu_button_click_onchat = @"qxapp_GiftMenu_button_click_onchat";
///群聊礼物按钮点击、群聊礼物按钮连击
static NSString * const GCTrack_qxapp_GiftMenu_button_click_group = @"qxapp_GiftMenu_button_click_group";
///选择礼物的点击
static NSString * const GCTrack_qxapp_GiftMenu_list_click = @"qxapp_GiftMenu_list_click";

/// 礼物商店列表点击事件
static NSString * const GCTrack_qxapp_GiftShop_list_click = @"qxapp_GiftShop_list_click";

#pragma mark - 贵族
/// 贵族会员订单列表点击
static NSString * const GCTrack_qxapp_Membership_list_click = @"qxapp_Membership_list_click";
/// 贵族会员点击事件
static NSString * const GCTrack_qxapp_Membership_button_click = @"qxapp_Membership_button_click";

#pragma mark - 守护
/// 守护列表中，用户操作弹窗展示
static NSString * const GCTrack_qxapp_Protect_module_show = @"qxapp_Protect_module_show";

/// 点击操作弹窗内的按钮
static NSString * const GCTrack_qxapp_Protect_button_click = @"qxapp_Protect_button_click";

#pragma mark - 全局

/// 任务完成的领取红包界面的展示
static NSString * const GCTrack_qxapp_MissionRB_page_show = @"qxapp_MissionRB_page_show";

/// 点击任务完成的领取红包按钮
static NSString * const GCTrack_qxapp_MissionRB_button_click = @"qxapp_MissionRB_button_click";

#pragma mark - 魔力合成


/// 添加礼物的点击
static NSString * const GCTrack_qxapp_HotChat_Button_Click_addgift = @"qxapp_HotChat_button_click_addgift";

/// 点击退回背包按钮
static NSString * const GCTrack_qxapp_HotChat_Button_Click = @"qxapp_HotChat_button_click";

/// 互动页面按钮的点击
static NSString * const GCTrack_qxapp_HotChat_Button_Click_Usepower = @"qxapp_HotChat_button_click_usepower";

#pragma mark - 家族

/// 家族红包弹窗点击加入领红包
static NSString * const GCTrack_qxapp_GroupRedbag_button_click = @"qxapp_GroupRedbag_button_click";


#pragma mark - 娱乐语聊房

/*
 * 互动交互首页
 */
/// 互动交友首页停留时长
static NSString * const GCTrack_qxapp_Interactive_page_tp = @"qxapp_Interactive_page_tp";

/// 互动交友首页头条模块点击（H5埋）
static NSString * const GCTrack_qxapp_Interactive_module_click = @"qxapp_Interactive_module_click";

/// 互动交友首页导航拍拍点击
static NSString * const GCTrack_qxapp_Interactive_tab_click = @"qxapp_Interactive_tab_click";

/// 互动交友首页房间list点击
static NSString * const GCTrack_qxapp_Interactive_list_click = @"qxapp_Interactive_list_click";

/// 互动交友首页创建房间按钮点击
static NSString * const GCTrack_qxapp_Interactive_button_click = @"qxapp_Interactive_button_click";

/// 互动交友页面浏览
static NSString * const GCTrack_qxapp_Interactive_page_view = @"qxapp_Interactive_page_view";

/*
 * 创建房间页
 */
/// 创建房间页返回上级页按钮点击
/// 创建房间页“创建”按钮点击
static NSString * const GCTrack_qxapp_CreateRoom_button_click = @"qxapp_CreateRoom_button_click";

/*
 * 拍拍房（全局）
 */
/// 拍拍房间页浏览
static NSString * const GCTrack_qxapp_AuctionRoom_page_view = @"qxapp_AuctionRoom_page_view";

/// 退出拍拍房
static NSString * const GCTrack_qxapp_AuctionRoom_page_exit = @"qxapp_AuctionRoom_page_exit";

/*
 * 拍拍房（页面交互按钮）
 */
/// 拍拍房间页用户头像及弹窗内的按钮点击
/// 拍拍房间页榜单按钮点击
/// 拍拍房间页房间收起按钮点击
/// 拍拍房间页“问号”按钮点击
/// 拍拍房间页对话框发送按钮点击
/// 拍拍房间页邀请按钮点击
/// 拍拍房间页礼物商店按钮点击
static NSString * const GCTrack_qxapp_AuctionRoom_button_click = @"qxapp_AuctionRoom_button_click";

/// 拍拍房间页出价1及出价10按钮点击
static NSString * const GCTrack_qxapp_AuctionRoom_button_click_bid = @"qxapp_AuctionRoom_button_click_bid";

/// 拍拍房间上麦
static NSString * const GCTrack_qxapp_AuctionRoom_module_click_mic = @"qxapp_AuctionRoom_module_click_mic";

/*
 * 拍拍房（礼物、余额不足弹窗）
 */
/// 拍拍房间页礼物页面按钮点击
static NSString * const GCTrack_qxapp_GiftMenu_button_click_auction = @"qxapp_GiftMenu_button_click_auction";

/*
 * 相亲交友房（全局）
 */
/// 相亲交友房间页浏览、展现
static NSString * const GCTrack_qxapp_DateRoom_page_view = @"qxapp_DateRoom_page_view";

/// 退出相亲交友房
static NSString * const GCTrack_qxapp_DateRoom_page_exit = @"qxapp_DateRoom_page_exit";

/*
 * 相亲交友房（页面交互按钮）
 */
/// 相亲交友房间页用户头像及弹窗内的按钮点击
/// 相亲交友房间页榜单按钮点击
/// 相亲交友房间收起按钮点击
/// 相亲交友房间页“问号”按钮点击
/// 相亲交友房间页对话框发送按钮点击
/// 相亲交友房间页邀请按钮点击
/// 相亲交友房间页礼物商店按钮点击
static NSString * const GCTrack_qxapp_DateRoom_button_click = @"qxapp_DateRoom_button_click";

/// 相亲交友房间参与游戏按钮点击
static NSString * const GCTrack_qxapp_DateRoom_button_click_join = @"qxapp_DateRoom_button_click_join";

/// 相亲交友房间选TA按钮点击
static NSString * const GCTrack_qxapp_DateRoom_button_click_choice = @"qxapp_DateRoom_button_click_choice";

/// 相亲房间上麦
static NSString * const GCTrack_qxapp_DateRoom_module_click_mic = @"qxapp_DateRoom_module_click_mic";

/*
 * 相亲交友房（礼物、余额不足弹窗）
 */
/// 相亲交友房间页礼物页面按钮点击
static NSString * const GCTrack_qxapp_GiftMenu_button_click_DateRoom = @"qxapp_GiftMenu_button_click_DateRoom";







#endif /* GCDefines_Track_h */



