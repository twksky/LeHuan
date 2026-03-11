//
//  LHMessageModel.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

#import <Foundation/Foundation.h>

@class LHSamlUsrModel;

typedef NS_ENUM(int, Go_Socket_MSG_UID){
    Go_Socket_MSG_UID_Sys = 10000,//系统通知UID
    Go_Socket_MSG_UID_Sys_1 = 10001,//曲谱1
    Go_Socket_MSG_UID_Sys_2 = 10002,//曲谱2
    Go_Socket_MSG_UID_Sys_3 = 10003,//曲谱3
//    Go_Socket_MSG_UID_Sys_4 = 10004,//曲谱4
};

//消息的发送的State
typedef enum {
    Go_Socket_Send_State_Wating_Pending = 0,  // pre待发送
    Go_Socket_Send_State_Sending_Delivering,   // 发送ing
    Go_Socket_Send_State_AlreadyDelivered,    // 已发送成功
    Go_Socket_Send_State_EorroFailure,      // 发送失败
}Go_Socket_Send_DeliveState;

typedef NS_ENUM(int, Go_Socket_Type)
{
    Go_Socket_Type_Notice = -1,
    Go_Socket_Type_NONE = 0,//未知
    Go_Socket_Type_Text = 1,
    Go_Socket_Type_Audio = 3,
    Go_Socket_Type_Image = 4,
};

#define HEIGHT_TABTOP       (56)
#define HEIGHT_TABBOTTOM       (69)
#define HEIGHT_TABBAR       (125+SafeAreaBottomHeight)      // 就是chatBox的高度

#define HEIGHT_SCREEN       [UIScreen mainScreen].bounds.size.height
#define WIDTH_SCREEN        [UIScreen mainScreen].bounds.size.width

#define     CHATBOX_BUTTON_WIDTH        40
#define     CHATBOX_SENDBUTTON_WIDTH        70

#define lh_db_sysMessage_gap_ 10.f

@interface LHOnlineModel : NSObject
@property(copy,nonatomic)NSString *status;//ONLINE:lhOline_Call:lhOline_Ac:lhOline_Off:
//不需要
@property(assign,nonatomic)int userId;
@end

@interface LHBodyModel : NSObject
//文本
@property(copy,nonatomic)NSString *text;
//图片
@property(copy,nonatomic)NSString *image;
//音频
@property(copy,nonatomic)NSString *audio;
@property(assign,nonatomic)int seconds;

@property(copy,nonatomic)NSString *mp4Url;

@property(copy,nonatomic)NSString *svgaUrl;

@property(copy,nonatomic)NSString *desc;
@property(copy,nonatomic)NSString *name;

//系统
@property(copy,nonatomic)NSString *content;//等于text
@property(copy,nonatomic)NSString *title;
@property(copy,nonatomic)NSString *btnText;

//自定
@property(copy,nonatomic)NSString *miIMGSandboxPath;//沙盒地址
@property(assign,nonatomic)int lhRedDotView;
//******************//******************//******************//******************
@property(copy,nonatomic)NSString *type;

@end

@interface LHMessageModel : NSObject
//****************
@property(strong,nonatomic)LHBodyModel *body;
@property(copy,nonatomic)NSString *msgId;
@property(assign,nonatomic)NSTimeInterval sendTime;//ms
@property(strong,nonatomic)LHSamlUsrModel *sendUser;
@property(copy,nonatomic)NSString *type;
@property(assign,nonatomic)Go_Socket_Type socketEnum;
//
@property(strong,nonatomic)LHSamlUsrModel *toUser;//自己定义的

//需要操作的userid
@property(assign,nonatomic)int caozUID;
@property(assign,nonatomic)BOOL isME;

//未读
@property (nonatomic , assign) int unRead;
// 消息发送状态
@property(assign,nonatomic)Go_Socket_Send_DeliveState deliveryState;

@property(assign,nonatomic)BOOL lh_db_hdg;//互动过

//data
@property(assign,nonatomic)long long clientMsgId;
@property(strong,nonatomic)LHBodyModel *data;

//自写的？？？？
@property(strong,nonatomic)LHOnlineModel *online;

-(NSString *)lh_StringMsgList_Func;

@end

@interface LHSamlUsrModel : NSObject

@property(copy,nonatomic)NSString *head;
@property(copy,nonatomic)NSString *name;
@property(assign,nonatomic)int shortId;
@property(assign,nonatomic)int userId;

@property(strong,nonatomic)LHOnlineModel *online;//

//@property(strong,nonatomic)MDetail *detail;

@end

@interface LHMessageFrameModel : NSObject

//气泡背景tupian
@property(assign,nonatomic)CGRect lhQiPViewFrame;

//聊天信息
@property (nonatomic, assign, readonly) CGRect lh_chatTextLabel_Frame;

//转圈
@property(assign,nonatomic)CGRect lh_activity_Frame;

//resend
@property(assign,nonatomic)CGRect lh_retry_Frame;

// 头像
@property (nonatomic, assign, readonly) CGRect lh_HeadFrame;

//timeH
@property (nonatomic, assign, readonly) CGFloat timeH;

//计算的高度
@property(assign,nonatomic)CGFloat lh_lh_cellH_;

/// 消息对象
@property(strong,nonatomic)LHMessageModel *model;

@property(assign,nonatomic)BOOL lh_First_Model;

@property(assign,nonatomic)BOOL lh_cache_;

@property(assign,nonatomic)BOOL report;

@end

@interface LHRoomMModel : NSObject

@property (nonatomic, assign) CGFloat lh_cellH_;

@property(copy,nonatomic)NSString *text;
@property(copy,nonatomic)NSString *head;
@property(copy,nonatomic)NSString *name;
@property(assign,nonatomic)int userId;

@end
