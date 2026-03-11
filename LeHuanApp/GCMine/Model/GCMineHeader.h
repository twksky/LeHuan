//
//  GCMineHeader.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#ifndef GCMineHeader_h
#define GCMineHeader_h

typedef enum : NSUInteger {
    GCMineCellStyle_UserInfo , //顶部用户信息
    GCMineCellStyle_Numbers , //好友,关注,粉丝，谁看过我
    
    GCMineCellStyle_RechareShare , //充值、分享
    GCMineCellStyle_FirstOperaion , // 任务中心、背包、在线客服、设置
    GCMineCellStyle_Banner , //广告位
    GCMineCellStyle_Sign,// 签到
    GCMineCellStyle_SecondOperation, // 第二位Op
    GCMineCellStyle_ThirdOperation,
    
    GCMineCellStyle_SecondTitle,
    
} QXMineCellStyle;


/// 功能点
typedef NS_ENUM(NSUInteger, GCMineOption) {
//    GCMineOption_Knapsack  , ///
    GCMineOption_Recharge,
    GCMineOption_Income,
    GCMineOption_Share,
//    GCMineOption_DayTask,
    GCMineOption_Certification,
    GCMineOption_Location,
    GCMineOption_Surport,
    GCMineOption_Settings,
    GCMineOption_Report,
    GCMineOption_Help,
    GCMineOption_UserHead, // 点击用户头像
    GCMineOption_EditUserInfo, // 编辑

    GCMineOption_VisitMe, // 谁看过我
    GCMineOption_SignIn,// 签到
    GCMineOption_Friend, // 好友
    GCMineOption_Follow,
    GCMineOption_Fans,
    GCMineOption_Beauty, //美颜
    GCMineOption_Accost, // 自定义搭讪语句
};
#endif /* GCMineHeader_h */
