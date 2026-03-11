//
//  GCAudioRoomPresenter+Mic.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//  麦位逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Mic) <QX9_GCAudioRoomMicViewDelegate_MY7, QX9_GCReceivedOnMicInvitationViewDelegate_MY7, QX9_GCReceiveBeGuestInvitationViewDelegate_MY7>

/// 点击麦位
- (void)didSelectedMic:(GCRoomMicModel *)mic;

/// 请求麦克风权限
- (void)requestMicrophonePermission:(void(^)(BOOL granted, BOOL open))completion;

/// 自己上麦
- (void)onMic:(GCRoomMicModel *)mic;

/// 自己下麦
- (void)offMic:(GCRoomMicModel *)mic;

/// 自己麦位静音/取消静音
- (void)muteMic:(BOOL)mute;

/// 邀请用户上麦
- (void)inviteMemberOnMic:(int64_t)userId;

/// 邀请成为嘉宾
- (void)inviteMemberBeGuest:(int64_t)userId;

/// 收到上麦邀请消息，展示弹窗
- (void)showOnMicInvitationView:(GCMessage *)msg;

/// 展示成为嘉宾邀请弹窗
- (void)showBeGuestInvitationView:(GCMessage *)msg;

/// 将用户踢下麦
- (void)removeMemberFromMic:(int64_t)userId;

/// 将用户闭麦（静音）
- (void)muteMemberFromMic:(int64_t)userId;

/// 更新说话状态
- (void)updateMicSpeaking:(BOOL)isSpeaking fromMember:(int64_t)memberId;

/// 用户成功上麦，更新数据
- (void)member:(QX9_GCRoomMember_MY7 *)member onMicSuccess:(GCRoomMicModel *)mic;

/// 用户成功下麦，更新数据
- (void)member:(QX9_GCRoomMember_MY7 *)member offMicSuccess:(GCRoomMicModel *)mic;

/// 申请上麦
- (void)requestOnMic:(GCRoomMicModel *)mic;

/// 根据权限自动上麦或申请上麦
- (void)onMicOrRequestOnMic:(GCRoomMicModel *)mic;

///上麦埋点
- (void)trackOnMic:(GCRoomMicModel *)onMic;
@end



