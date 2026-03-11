//
//  GCAudioRoomAnnouncementView.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/2.
//

#import "QX9_GCAudioRoomAnnouncementView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFModule/AFTextModule.h>
#import <GCPublic/GCDataSource.h>
#import "GCAudioRoomViewModel.h"
#import <GCPublic/UITextView+Extension.h>

@interface QX9_GCAudioRoomAnnouncementView_MY7()
/* 全屏背景按钮 */
@property(nonatomic,strong)UIButton *fullScreenBgBtn;
/* 内容View */
@property(nonatomic,strong)UIView *contentView;
/* 房间公告 */
@property(nonatomic,strong)UILabel *titLab;
/* 编辑按钮 */
@property(nonatomic,strong)UIButton *editBtn;
/* 保存按钮 */
@property(nonatomic,strong)UIButton *saveBtn;
/* 空页面 */
@property(nonatomic,strong)UIView *emptyView;
/* 空白页 */
@property(nonatomic,strong)UIButton *emptyBtn;
/* 公告内容 */
@property(nonatomic,strong)UITextView *contentTF;

/* 键盘高度 */
@property(nonatomic,assign)CGFloat keyboardH;
/* roomVM */
@property(nonatomic,strong)GCAudioRoomViewModel *roomVM;
@end

@implementation QX9_GCAudioRoomAnnouncementView_MY7


// 展示页面
-(instancetype)showRoomAnnouncementViewWithRoomVM:(GCAudioRoomViewModel *)roomVM{
    QX9_GCAudioRoomAnnouncementView_MY7 *announcementView = [[QX9_GCAudioRoomAnnouncementView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, Screen_H))];
    UIWindow *window = [GCModuleService getKeyWindow];
    [window addSubview:announcementView];
    // 数据
    announcementView.roomVM = roomVM;
    announcementView.contentTF.text = roomVM.room.announcement;
    announcementView.emptyView.hidden = roomVM.room.announcement.length > 0 ? YES : NO;
    announcementView.editBtn.hidden = !roomVM.localMember.isOwner;
    announcementView.contentView.frame = CGRectMake(0, Screen_H, Screen_W, [announcementView getContentTextHeigthWithText:roomVM.room.announcement]);
    [announcementView setContentViewCorner];
    // 更新约束
    [announcementView updateInputTFWithBottomH:20 + SafeArea_H];
    __block CGRect frame = announcementView.contentView.frame;
    [UIView animateWithDuration:0.25 animations:^{
        frame.origin.y = frame.origin.y - frame.size.height;
        announcementView.contentView.frame = frame;
    }];
    
    return announcementView;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // 注册键盘通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
        
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    // 全频按钮
    [self addSubview:self.fullScreenBgBtn];
    // 内容背景
    [self addSubview:self.contentView];
    // 公告内容
    [self.contentView addSubview:self.contentTF];
    [self.contentTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(48);
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.bottom.mas_equalTo(-(20 + SafeArea_H));
    }];
    self.contentTF.editable = NO;
    // 空页面
    [self.contentView addSubview:self.emptyView];
    [self.emptyView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    [self.emptyView addSubview:self.emptyBtn];
    [self.emptyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(100, 120));
        make.centerX.centerY.equalTo(self.emptyView);
    }];
    [self.emptyBtn layoutButtonWithEdgeInsetsStyle:(GCButtonEdgeInsetsStyleTop) imageTitleSpace:0];
    // 房间标题
    [self.contentView addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(16);
        make.height.mas_equalTo(22);
    }];
    // 编辑按钮
    [self.contentView addSubview:self.editBtn];
    [self.editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(50, 18));
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.titLab.mas_centerY);
    }];
    [self.editBtn layoutButtonWithEdgeInsetsStyle:(GCButtonEdgeInsetsStyleRight) imageTitleSpace:0];
    // 保存按钮
    [self.contentView addSubview:self.saveBtn];
    [self.saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(50, 30));
        make.right.mas_equalTo(-12);
        make.centerY.equalTo(self.titLab.mas_centerY);
    }];
}

#pragma mark - lazy
-(UIButton *)fullScreenBgBtn{
    if (!_fullScreenBgBtn) {
        _fullScreenBgBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
//        [_fullScreenBgBtn setBackgroundColor:GCColorFromStringA(@"000000", 0.6)];
        [_fullScreenBgBtn addTarget:self action:@selector(fullscreenBgClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _fullScreenBgBtn;
}
-(UIView *)contentView{
    if (!_contentView) {
        _contentView = [[UIView alloc] initWithFrame:CGRectZero];
        _contentView.backgroundColor = [UIColor whiteColor];
    }
    return _contentView;
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Semibold(12);
        _titLab.text = @"房间公告";
        
    }
    return _titLab;
}
-(UIView *)emptyView{
    if (!_emptyView) {
        _emptyView = [UIView new];
        _emptyView.backgroundColor = [UIColor whiteColor];
    }
    return _emptyView;
}
-(UIButton *)editBtn{
    if (!_editBtn) {
        _editBtn = [UIButton new];
        [_editBtn setTitle:@"编辑" forState:UIControlStateNormal];
        [_editBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _editBtn.titleLabel.font = GCFont_Regular(12);
        [_editBtn addTarget:self action:@selector(editClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_editBtn setImage:[GCRoomModuleService imageNamed:@"room_announce_more"] forState:0];
    }
    return _editBtn;
}
-(UIButton *)saveBtn{
    if (!_saveBtn) {
        _saveBtn = [UIButton new];
        _saveBtn.hidden = YES;
        [_saveBtn setTitle:@"保存" forState:UIControlStateNormal];
        [_saveBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_saveBtn setBackgroundColor:GCColor_Main];
        _saveBtn.titleLabel.font = GCFont_Regular(14);
        GCViewRadius(_saveBtn, 8);
        [_saveBtn addTarget:self action:@selector(saveClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _saveBtn;
}
-(UIButton *)emptyBtn{
    if (!_emptyBtn) {
        _emptyBtn = [UIButton new];
        _emptyBtn.userInteractionEnabled = NO;
        [_emptyBtn setTitle:@"暂无公告" forState:UIControlStateNormal];
        [_emptyBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        _emptyBtn.titleLabel.font = GCFont_Regular(14);
        [_emptyBtn setImage:[GCModuleService imageNamed:@"pagestate_emptyGray"] forState:0];
    }
    return _emptyBtn;
}
-(UITextView *)contentTF{
    if (!_contentTF) {
        _contentTF = [UITextView new];
        _contentTF.font = GCFont_Regular(14);
        _contentTF.module.maxLenght = 500;// 限制500
        _contentTF.gc_placeHolderColor = GCColor_Text4;
        _contentTF.gc_placeHolder = @"请输入房间公告";
        _contentTF.textContainerInset = UIEdgeInsetsZero;//去除 textView 上下边距
        _contentTF.textContainer.lineFragmentPadding = 0;//去除 textView 左右边距
        _contentTF.module.beyondRestrictionHandle = ^(AFInputRestrictionOptions restriction) {
            MWToast.showMsg(@"公告最多500个字");
        };
    }
    return _contentTF;
}
#pragma mark - event

// 设置背景圆角
-(void)setContentViewCorner{
    // 单边圆角：
     UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:_contentView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(24, 24)];
     CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
     maskLayer.frame = _contentView.bounds;
     maskLayer.path = maskPath.CGPath;
    _contentView.layer.mask = maskLayer;
}
// 计算弹出内容高度
-(CGFloat)getContentTextHeigthWithText:(NSString *)contentText{
    CGFloat textTop = 48;
    CGFloat textBottom = 20 + SafeArea_H;
    
    CGFloat maxTextH = 284;
    CGFloat minTextH = 110;
    CGFloat textH = [contentText sizeThatFits:CGSizeMake(Screen_W - 20*2, maxTextH) font:GCFont_Regular(14) lineBreakMode:NSLineBreakByWordWrapping].height;
    GCLog(@"%f",textH);
    if (textH >= maxTextH) {
        textH = maxTextH;
    }
    else if (textH <= minTextH){
        textH = minTextH;
    }
    return textH + textTop + textBottom;
}
// 修改输入文本底部约束
-(void)updateInputTFWithBottomH:(CGFloat)bottomH{
    [self.contentTF mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(48);
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.bottom.mas_equalTo(-bottomH);
    }];
}
// 点击背景
-(void)fullscreenBgClicked:(UIButton *)button{
    
    // 是编辑状态
    if (self.contentTF.editable) {
        [self setContentTFWithIsFirstResponder:NO];
    }
    else{
        [self removeFromSuperview];
    }
    
}
// 编辑
-(void)editClicked:(UIButton *)button{
    self.emptyView.hidden = YES;
    [self setContentTFWithIsFirstResponder:YES];
}
// 保存
-(void)saveClicked:(UIButton *)button{
    [self setContentTFWithIsFirstResponder:NO];
    // 请求接口
    if (![self.roomVM.room.announcement isEqualToString:self.contentTF.text]) {
        [self requestRoomAnnouncement];
    }
    if (self.contentTF.text.length <= 0) {
        self.emptyView.hidden = NO;
    }
}
// 文本输入
-(void)setContentTFWithIsFirstResponder:(BOOL)isFirstResponder{
    self.contentTF.editable = isFirstResponder;
    self.editBtn.hidden = isFirstResponder;
    self.saveBtn.hidden = !isFirstResponder;
    if (isFirstResponder) {
        self.titLab.textColor = GCColor_Text4;
        self.titLab.font = GCFont_Regular(11);
        [self.contentTF becomeFirstResponder];// 成为第一响应者
    }
    else{
        self.titLab.textColor = GCColor_Text1;
        self.titLab.font = GCFont_Semibold(12);
        [self.contentTF resignFirstResponder];// 失去第一响应者
    }
}

#pragma mark - 键盘
- (void)keyboardWillShow:(NSNotification *)noti {
    if (!self.contentTF.isFirstResponder) {
        return;
    }
    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    self.keyboardH = keyboardFrame.size.height;
    [self updateFrameWithAnimationDuration:duration isShow:YES];
}

- (void)keyboardWillHide:(NSNotification *)noti {
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    [self updateFrameWithAnimationDuration:duration isShow:NO];
}

#pragma mark - Frame更新
/// 更新Frame
- (void)updateFrameWithAnimationDuration:(NSTimeInterval)duration isShow:(BOOL)isShow{
    [UIView animateWithDuration:duration animations:^{
        if (isShow) {
            self.contentView.frame = CGRectMake(0,Screen_H - (self.keyboardH + 235), Screen_W, 235);
            [self setContentViewCorner];
            // 更新约束
            [self updateInputTFWithBottomH:13];
        }
        else{
            self.contentView.frame = CGRectMake(0,Screen_H - ([self getContentTextHeigthWithText:self.contentTF.text]), Screen_W, [self getContentTextHeigthWithText:self.contentTF.text]);
            [self setContentViewCorner];
            // 更新约束
            [self updateInputTFWithBottomH:20 + SafeArea_H];
            
        }
    }];
}

#pragma mark - 接口

// 请求更新房间公告
-(void)requestRoomAnnouncement{
    WeakSelf(self);
    if (self.roomVM.mode == GCRoomModeAuction || self.roomVM.mode == GCRoomModeMatchMaking) {
        [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            if (response.isSuccess) {
                self.roomVM.room.announcement = self.contentTF.text;
            }
        }]updatePlayRoomInfoWithRoomId:self.roomVM.roomId filedOp:GCRoomInfoTypeAnnouncement value:self.contentTF.text];
    }
    else{
        [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    StrongSelf(self);
                    self.roomVM.room.announcement = self.contentTF.text;
                }
        }]updatAnnouncement:self.contentTF.text forRoom:self.roomVM.roomId mode:self.roomVM.mode];
    }
}
@end
