//
//  LHGlob.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>

//@class LGAudioPlayer;

@class FBaseHalfNavigationController;

//

typedef NS_ENUM(int, Global_Login_Status_Type) {
    Global_Login_Status_Type_None,//无帐号
    Global_Login_Status_Type_Visitor,//
    Global_Login_Status_Type_User_6,//有帐号
    Global_Login_Status_Type_User_6_Succuss,//有帐号
};

extern UIWindow * Global_LH_Windows;

extern UIViewController * Global_lh_Current_VC;

extern BOOL Global_F_Network_Status;

extern BOOL Global_F_i;

extern SystemSoundID soundID1;//呼出
extern SystemSoundID soundID2;//呼出
extern SystemSoundID soundID3;//playVoice呼入

//extern LGAudioPlayer *Global_Player;

extern Global_Login_Status_Type Global_Login_Status;//

//msg
extern int Global_pushUid;
extern long long Chat_TheLastTime;
extern dispatch_queue_t lh_db_Global_Var_DatabaseQueue;
