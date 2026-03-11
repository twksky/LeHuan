//
//  GCCreateAudioPlayRoomViewController.m
//  AFBrowser
//
//  Created by pst on 2022/6/17.
//

#import "QX9_GCCreateAudioPlayRoomViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCCreateAudioRoomProvacyView_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCreateAudioPlayRoomTypeView_MY7.h"
#import "QX9_GCCreateAudioPlayRoomNameView_MY7.h"
#import "QX9_GCCreateAudioPlayRoomModel_MY7.h"
#import "QX9_GCCreateAudioPlayRoomReviewingViewController_MY7.h"
#import "QX9_GCCreateAudioPlayRoomCustomModel_MY7.h"
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCCreateAudioPlayRoomViewController_MY7 ()

/* 房间背景 */
@property(nonatomic,strong)UIImageView *roomBgImg;
/* 房间名称 */
@property(nonatomic,strong)QX9_GCCreateAudioPlayRoomNameView_MY7 *nameView;
/* 房间类型 */
@property(nonatomic,strong)QX9_GCCreateAudioPlayRoomTypeView_MY7 *typeView;
/* 是否 不同意协议（默认同意） */
@property(nonatomic,assign)BOOL isDisAgreeProtocol;
/* 创建 */
@property(nonatomic,strong)UIButton *sureBtn;
/* 协议 */
@property(nonatomic,strong)QX9_GCCreateAudioRoomProvacyView_MY7 *provacyView;

/* 当前房间类型 */
@property(nonatomic,strong)QX9_GCCreateAudioPlayRoomCustomModel_MY7 *roomCusModel;
@end

@implementation QX9_GCCreateAudioPlayRoomViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
    [self setData];
}

#pragma mark - data
// 设置数据
-(void)setData{
    self.nameView.model = self.roomCusModel;
    self.typeView.model = self.roomCusModel;
}

#pragma mark - UI

-(void)configSubview{
    // 房间背景
    [self.view addSubview:self.roomBgImg];
    [self.roomBgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
        
    }];
    // 导航栏
    [self setNavi];
    // 房间名
    [self.view addSubview:self.nameView];
    [self.nameView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.height.mas_equalTo(22 + 4 + 40);
        make.top.mas_equalTo(4 + NaviBar_H);
    }];
    // 房间类型
    [self.view addSubview:self.typeView];
    [self.typeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.height.mas_equalTo(22 + 4 + 100);
        make.top.equalTo(self.nameView.mas_bottom).mas_offset(14);
    }];
    // 创建按钮
    [self.view addSubview:self.sureBtn];
    [self.sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(50);
        make.right.mas_equalTo(-32);
        make.left.mas_equalTo(32);
        make.bottom.mas_equalTo(-(NaviBar_H + 16));
    }];
    // 协议
    [self.view addSubview:self.provacyView];
    [self.provacyView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.height.mas_equalTo(18);
        make.bottom.equalTo(self.sureBtn.mas_top).mas_offset(-18);
    }];
}

#pragma mark - lazy

- (void)setNavi {
    
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor clearColor] showLine:NO];
    self.hidesNavigationBar = YES;
    // 标题
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = UIColor.whiteColor;
    title.text = @"创建房间";
    [self.navigationView addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
    // 返回
    UIButton *backBtn = [UIButton new];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.left.offset(0);
        make.width.mas_equalTo(62);
        make.height.mas_equalTo(22);
    }];

}

-(QX9_GCCreateAudioPlayRoomCustomModel_MY7 *)roomCusModel{
    if (!_roomCusModel) {
        _roomCusModel = QX9_GCCreateAudioPlayRoomCustomModel_MY7.new;
        _roomCusModel.roomType = GCRoomModeAuction;// 默认选中拍拍房
    }
    return _roomCusModel;
}

// 房间背景
-(UIImageView *)roomBgImg{
    if (!_roomBgImg) {
        _roomBgImg = [UIImageView new];
        _roomBgImg.image = [GCRoomModuleService imageNamed:@"room_bg_0"];
        _roomBgImg.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addTapAction)];
        [_roomBgImg addGestureRecognizer:singleTap];
    }
    return _roomBgImg;
}
-(QX9_GCCreateAudioPlayRoomNameView_MY7 *)nameView{
    if (!_nameView) {
        _nameView = QX9_GCCreateAudioPlayRoomNameView_MY7.new;
    }
    return _nameView;
}
- (QX9_GCCreateAudioPlayRoomTypeView_MY7 *)typeView{
    if (!_typeView) {
        _typeView = [QX9_GCCreateAudioPlayRoomTypeView_MY7 new];
        WeakSelf(self);
        _typeView.selectRoomTypeHandler = ^(GCRoomMode roomType) {
            StrongSelf(self);
            switch (roomType) {
                case GCRoomModeAuction:
                {
                    self.roomBgImg.image = [GCRoomModuleService imageNamed:@"room_bg_0"];
                }
                    break;
                case GCRoomModeMatchMaking:
                {
                    self.roomBgImg.image = [GCRoomModuleService imageNamed:@"room_bg_matchMaking"];
                }
                    break;
                default:
                    break;
            }
        };
    }
    return _typeView;
}

// 协议
- (QX9_GCCreateAudioRoomProvacyView_MY7 *)provacyView{
    if (!_provacyView) {
        _provacyView = [[QX9_GCCreateAudioRoomProvacyView_MY7 alloc] initWithIsPlayRoom:YES];
        WeakSelf(self);
        // 点击同意/不同意
        _provacyView.clickAgreeActionHandler = ^(BOOL isAgree) {
            StrongSelf(self);
            self.isDisAgreeProtocol = !isAgree;
        };
        // 点击协议
        _provacyView.clickProvacyActionHandler = ^{
            StrongSelf(self);
            //协议点击
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeAudioRoom]];
            [self.navigationController pushViewController:vc animated:YES];
        };
    }
    return _provacyView;
}
// 确认按钮
-(UIButton *)sureBtn{
    if (!_sureBtn) {
        _sureBtn = [UIButton new];
        [_sureBtn setTitle:@"创建" forState:UIControlStateNormal];
        [_sureBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_sureBtn setBackgroundColor:GCColor_Main];
        _sureBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_sureBtn, 10);
        [_sureBtn addTarget:self action:@selector(sureClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sureBtn;
}
#pragma mark - event

// 返回
-(void)backAction:(UIButton *)button{
    [self.navigationController popViewControllerAnimated:YES];
}

// 关闭键盘
-(void)addTapAction{
    [self.view endEditing:YES];
}

// 点击创建(保存数据)
-(void)sureClicked:(UIButton *)button{

}

#pragma mark - 进入语聊房
-(void)enterAudioRoomWithRoomId:(int64_t)roomId{
   
}

#pragma mark - 接口
// 请求创建房间
-(void)requestCreateRoom{
  
}


@end
