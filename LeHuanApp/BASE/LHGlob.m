//
//  LHGlob.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

#import "LHGlob.h"
#import "LeHuanApp-Swift.h"

UIWindow * Global_LH_Windows;

UIViewController * Global_lh_Current_VC;

BOOL Global_F_Network_Status;

BOOL Global_F_i;

SystemSoundID soundID1;//呼之欲出
SystemSoundID soundID2;//呼之欲出
SystemSoundID soundID3;//playVoice呼入

Global_Login_Status_Type Global_Login_Status;//

//
int Global_pushUid;
long long Chat_TheLastTime;
dispatch_queue_t lh_db_Global_Var_DatabaseQueue;

