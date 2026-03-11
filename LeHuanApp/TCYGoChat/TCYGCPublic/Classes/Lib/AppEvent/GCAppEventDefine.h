//
//  GCAppEventDefine.h
//  Pods
//
//  Created by Apple on 2023/6/3.
//

#ifndef GCAppEventDefine_h
#define GCAppEventDefine_h

struct
GCEvent {
    NSString *event; //事件名称
    //NSString *op; //事件编号
    int32_t op; //事件编号
    NSString *source; // 场景
};
// 自定义结构体
typedef struct CG_BOXABLE GCEvent GCEvent;



struct
GCRtcExt {
    NSString *videoCallTimeType ; // 通话时长类型
    NSString *videoCallTimeDesc ; // 通话描述
    int32_t time; // 通话时长
};
// 自定义结构体
typedef struct CG_BOXABLE GCRtcExt GCRtcExt;




#pragma mark - 首页
// 推荐-私信
static const GCEvent UEvent_Recommend_Private = {@"recommend-private", 10001,@""};


// 推荐-头像
static const GCEvent UEvent_Recommend_Home = {@"recommend-home", 10002,@""};


// 推荐-搭讪
static const GCEvent UEvent_Recommend_Accost = {@"recommend-accost", 10009,@""};



// 附近-私信
static const GCEvent UEvent_Nearby_Private = {@"nearby-private", 10003,@""};
// 附近-头像
static const GCEvent UEvent_Nearby_Home = {@"nearby-home", 10004,@""};

// 附近-搭讪
static const GCEvent UEvent_Nearby_Accost = {@"nearby-accost", 100010,@""};

#pragma mark - 动态

// 动态-私信
static const GCEvent UEvent_Dynamic_Private = {@"dynamic-private", 10005,@""};

// 动态-头像
static const GCEvent UEvent_Dynamic_Home = {@"dynamic-home", 10006,@""};

// 动态-搭讪
static const GCEvent UEvent_Dynamic_Accost = {@"dynamic-home", 100011,@""};

// 动态-搭讪
static const GCEvent UEvent_Dynamic_Details = {@"dynamic-details", 10007 ,@""};


#pragma mark - 消息

static const GCEvent UEvent_Love_Message = {@"Love-message", 10008, @""};

// 消息页面一件搭讪
static const GCEvent UEvent_Chat_Up_Click = {@"chat-up-click", 410001,@""};

// 下一条消息
static const GCEvent UEvent_Next_Message_Click = {@"next-message-click", 410011};

// 未回复消息
static const GCEvent UEvent_Noresponse_Message_Click = {@"noresponse-message-click", 411011,@""};




#pragma mark - 视频链路相关的埋点
// 私信视频
static const GCEvent UEvent_Chat_Video_Click = {@"chat_video_click_eventId", 2801,@""};

// 视频速配
static const GCEvent UEvent_Match_Video_Click = {@"match_video_click_eventId", 2802,@""};

// 视频推荐
static const GCEvent UEvent_Recommend_Video_Click = {@"recommend_video_click_eventId", 2803,@""};

// 首页视频
static const GCEvent UEvent_Video_Home_Click = {@"video_home_click_eventId", 2805,@""};

// 视频秀
static const GCEvent UEvent_Video_Show_Click = {@"video_show_click_eventId", 2806,@""};

// 其他视频 （约会、主页视频拨打）
static const GCEvent UEvent_Other_Video_Click = {@"other_video_click_eventId", 2804,@""};


#pragma mark - 系统自动挂断 ====================

//私信按钮进行视频聊天系统自动挂断
static const GCEvent UEvent_System_Auto_End_Video_Chat = {@"system_error_auto_call_end_eventId", 2821,@"video_chat_bottom_button"};

//视频匹配进行视频聊天系统自动挂断
static const GCEvent UEvent_System_Auto_End_Video_Match = {@"system_error_auto_call_end_eventId", 2822,@"video_match"};

//视频推荐进行视频聊天系统自动挂断
static const GCEvent UEvent_System_Auto_End_Video_Recommend = {@"system_error_auto_call_end_eventId", 2823,@"video_recommend"};

//其他模块进行视频聊天系统自动挂断
static const GCEvent UEvent_System_Auto_End_Video_Other = {@"system_error_auto_call_end_eventId", 2824,@"video_other"};

//首页模块进行视频聊天系统自动挂断
static const GCEvent UEvent_System_Auto_End_Video_Home = {@"system_error_auto_call_end_eventId", 2825,@"video_home"};

//视频秀模块进行视频聊天系统自动挂断
static const GCEvent UEvent_System_Auto_End_Video_Show = {@"system_error_auto_call_end_eventId", 2826,@"video_show"};



#pragma mark - 对方拒绝 ====================

//私信按钮进行视频聊天对方拒绝
static const GCEvent UEvent_User_Reject_Show = {@"to_user_reject_video_call_eventId", 2831,@"video_chat_bottom_button"};

//私信按钮进行视频聊天对方拒绝
static const GCEvent UEvent_User_Reject_Video_Match = {@"to_user_reject_video_call_eventId", 2832,@"video_match"};


//视频推荐进行视频聊天对方拒绝
static const GCEvent UEvent_User_Reject_Video_Recommend = {@"to_user_reject_video_call_eventId", 2833,@"video_recommend"};

//视频推荐进行视频聊天对方拒绝
static const GCEvent UEvent_User_Reject_Video_Other = {@"to_user_reject_video_call_eventId", 2834,@"video_other"};


//首页模块进行视频聊天系统对方拒绝
static const GCEvent UEvent_User_Reject_Video_Home = {@"to_user_reject_video_call_eventId", 2835,@"video_home"};


//首页模块进行视频聊天系统对方拒绝
static const GCEvent UEvent_User_Reject_Video_Show = {@"to_user_reject_video_call_eventId", 2836,@"video_show"};


#pragma mark - 自己取消 ====================
//私信按钮进行视频聊天自己取消
static const GCEvent UEvent_Self_Cancel_Chat = {@"self_user_cancel_video_call_eventId", 2841,@"video_chat_bottom_button"};

//私信按钮进行视频聊天自己取消
static const GCEvent UEvent_Self_Cancel_Video_Match = {@"self_user_cancel_video_call_eventId", 2842,@"video_match"};

//私信按钮进行视频聊天自己取消
static const GCEvent UEvent_Self_Cancel_Video_Recommend = {@"self_user_cancel_video_call_eventId", 2843,@"video_recommend"};

//私信按钮进行视频聊天自己取消
static const GCEvent UEvent_Self_Cancel_Video_Other = {@"self_user_cancel_video_call_eventId", 2844,@"video_other"};

//私信按钮进行视频聊天自己取消
static const GCEvent UEvent_Self_Cancel_Video_Home = {@"self_user_cancel_video_call_eventId", 2845,@"video_home"};

//私信按钮进行视频聊天自己取消
static const GCEvent UEvent_Self_Cancel_Video_Show = {@"self_user_cancel_video_call_eventId", 2846,@"video_show"};

#pragma mark - 视频通话时长 ====================

static const GCEvent UEvent_Time_Video_Chat = {@"time_video_call_eventId", 2880,@"video_chat_bottom_button"};
static const GCEvent UEvent_Time_Video_Match = {@"time_video_call_eventId", 2880,@"video_match"};
static const GCEvent UEvent_Time_Video_Recommend = {@"time_video_call_eventId", 2880,@"video_recommend"};
static const GCEvent UEvent_Time_Video_Other = {@"time_video_call_eventId", 2880,@"video_other"};
static const GCEvent UEvent_Time_Video_Home = {@"time_video_call_eventId", 2880,@"video_home"};
static const GCEvent UEvent_Time_Video_Show = {@"time_video_call_eventId", 2880,@"video_show"};


#pragma mark -  =========超时未接听
static const GCEvent UEvent_TimeOut_Video_Chat = {@"timeout_cancel_video_call_eventId", 2851,@"video_chat_bottom_button"};
static const GCEvent UEvent_TimeOut_Video_Match = {@"timeout_cancel_video_call_eventId", 2852,@"video_match"};
static const GCEvent UEvent_TimeOut_Video_Recommend = {@"timeout_cancel_video_call_eventId", 2853,@"video_recommend"};
static const GCEvent UEvent_TimeOut_Video_Other = {@"timeout_cancel_video_call_eventId", 2854,@"video_other"};
static const GCEvent UEvent_TimeOut_Video_Home = {@"timeout_cancel_video_call_eventId", 2855,@"video_home"};
static const GCEvent UEvent_TimeOut_Video_Show = {@"timeout_cancel_video_call_eventId", 2856,@"video_show"};

#pragma mark - -========成功接听
static const GCEvent UEvent_Connected_Success_Chat = {@"connected_eventId", 2861,@"video_chat_bottom_button"};
static const GCEvent UEvent_Connected_Success_Video_Match = {@"connected_eventId", 2862,@"video_match"};
static const GCEvent UEvent_Connected_Success_Video_Recommend = {@"connected_eventId", 2863,@"video_recommend"};
static const GCEvent UEvent_Connected_Success_Video_Other = {@"connected_eventId", 2864,@"video_other"};
static const GCEvent UEvent_Connected_Success_Video_Home = {@"connected_eventId", 2865,@"video_home"};
static const GCEvent UEvent_Connected_Success_Video_Show = {@"connected_eventId", 2866,@"video_show"};

#pragma mark - -========主动挂断
static const GCEvent UEvent_Hangup_Video_Chat = {@"hangup_video_call_video_call_eventId", 2871,@"video_chat_bottom_button"};
static const GCEvent UEvent_Hangup_Video_Match = {@"hangup_video_call_video_call_eventId", 2872,@"video_match"};
static const GCEvent UEvent_Hangup_Video_Recommend = {@"hangup_video_call_video_call_eventId", 2873,@"video_recommend"};
static const GCEvent UEvent_Hangup_Video_Other = {@"hangup_video_call_video_call_eventId", 2874,@"video_other"};
static const GCEvent UEvent_Hangup_Video_Home = {@"hangup_video_call_video_call_eventId", 2875,@"video_home"};
static const GCEvent UEvent_Hangup_Video_Show = {@"hangup_video_call_video_call_eventId", 2876,@"video_show"};


#pragma mark - 男用户自动弹出拨打提示框

//主动触发次数
static const GCEvent UEvent_Video_Hint_Active_Call_Rrigger = {@"video_hint_active_call", 2100,@""};
// 主动拨打次数
static const GCEvent UEvent_Video_Hint_Active_Call_Touch = {@"video_hint_active_call", 2101,@""};
// 拨打成功
static const GCEvent UEvent_Video_Hint_Active_Call_Success = {@"video_hint_active_call", 2867,@""};
#endif /* GCAppEventDefine_h */


#pragma mark - 阅后即焚埋点
//发送阅后即焚
static const GCEvent UEvent_ephemeral_media_send_Click = {@"ephemeral_media_send", 6301,@""};

//发布成功
static const GCEvent UEvent_ephemeral_publish_success = {@"ephemeral_publish_success", 6302,@""};

//发布失败
static const GCEvent UEvent_ephemeral_publish_fail = {@"ephemeral_publish_fail", 6303,@""};

//打开
static const GCEvent UEvent_ephemeral_view_open = {@"ephemeral_view_open", 6304,@""};

//开始查看
static const GCEvent UEvent_ephemeral_view_show = {@"ephemeral_view_show", 6305,@""};

//关闭
static const GCEvent UEvent_ephemeral_view_close = {@"ephemeral_view_close", 6306,@""};

#pragma mark - 心愿单埋点
//心愿单入口
static const GCEvent UEvent_wishlist_panel_entrance_click = {@"wishlist_panel_entrance_click", 6201,@""};

static const GCEvent UEvent_wishlist_accept = {@"wishlist_accept", 6205,@""};

//心愿单等级卡点击
static const GCEvent UEvent_wishlist_card_level_click = {@"wishlist_card_level_click", 6241,@""};
//心愿单引导开始
static const GCEvent UEvent_wishlist_guide_start_click = {@"wishlist_guide_start_click", 6242,@""};
//心愿单引导结束
static const GCEvent UEvent_wishlist_guide_end_click = {@"wishlist_guide_end_click", 6243,@""};

static const GCEvent UEvent_rankinglist_click = {@"rankinglist_click", 6220,@""};
static const GCEvent UEvent_wish_guide_trigger = {@"wish_guide_trigger", 6230,@""};
static const GCEvent UEvent_wish_guide_finish = {@"wish_guide_finish", 6239,@""};

#pragma mark - 实物礼物埋点
//进入礼物面板
static const GCEvent UEvent_phy_gift_panel_show = {@"phy_gift_panel_show", 6101,@""};
//礼物屋入口点击（预留：例如列表/H5入口点击礼物屋）
static const GCEvent UEvent_phy_gift_panel_click = {@"phy_gift_panel_click", 6124,@""};
//点击强引导进入实物礼物
static const GCEvent UEvent_phy_gift_recommendation_click = {@"phy_gift_recommendation_click", 6102,@""};
//实物礼物标签点击
static const GCEvent UEvent_phy_gift_tab_click = {@"phy_gift_tab_click", 6103,@""};
//实物礼物性别tab点击
static const GCEvent UEvent_phy_gift_tab_gender_click = {@"phy_gift_tab_gender_click", 6123,@""};
//点击单个礼物
static const GCEvent UEvent_phy_gift_item_impression = {@"phy_gift_item_impression", 6104,@""};
//实物礼物发送
static const GCEvent UEvent_phy_gift_send = {@"phy_gift_send", 6105,@""};
//实物礼物收到
static const GCEvent UEvent_phy_gift_receive = {@"phy_gift_receive", 6106,@""};
//礼物屋联系客服
static const GCEvent UEvent_phy_gift_connect_service = {@"phy_gift_connect_service", 6107,@""};
//联系客服点击（区分入口：kind 1 领取实物券，2 我要兑换）
static const GCEvent UEvent_phy_gift_connect_service_click = {@"phy_gift_connect_service_click", 6127,@""};
//上传返图点击
static const GCEvent UEvent_phy_gift_upload_pic = {@"phy_gift_upload_pic", 6108,@""};
//礼物屋排行榜点击
static const GCEvent UEvent_phy_gift_rank_click = {@"phy_gift_rank_click", 6125,@""};
//兑换点击（领取实物券 / 我要兑换）
static const GCEvent UEvent_phy_gift_exchange_click = {@"phy_gift_exchange_click", 6126,@""};
//上传返图入口点击（跳转到上传页）
static const GCEvent UEvent_phy_gift_up_img_click = {@"phy_gift_up_img_click", 6128,@""};





