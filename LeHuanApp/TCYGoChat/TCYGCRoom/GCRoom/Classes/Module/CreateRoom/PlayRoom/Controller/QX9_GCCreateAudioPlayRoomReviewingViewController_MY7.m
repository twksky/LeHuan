//
//  GCCreateAudioPlayRoomReviewingViewController.m
//  AFBrowser
//
//  Created by pst on 2022/6/17.
//

#import "QX9_GCCreateAudioPlayRoomReviewingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>


@interface QX9_GCCreateAudioPlayRoomReviewingViewController_MY7 ()
/* 提交成功 */
@property(nonatomic,strong)UIButton *sureBtn;
/* 副标题 */
@property(nonatomic,strong)UILabel *descLab;
/* 返回 */
@property(nonatomic,strong)UIButton *backBtn;
@end

@implementation QX9_GCCreateAudioPlayRoomReviewingViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self configSubview];
}

#pragma mark - UI

-(void)configSubview{
    // 导航栏
    [self setNavi];
    // 提交按钮
    [self.view addSubview:self.sureBtn];
    [self.sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.height.mas_equalTo(80 + 16 + 26);
        make.top.mas_equalTo(NaviBar_H + 110);
    }];
    [self.sureBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:16];
    // 描述
    [self.view addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.equalTo(self.sureBtn.mas_bottom).mas_offset(26);
    }];
    // 返回
    [self.view addSubview:self.backBtn];
    [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(56);
        make.right.mas_equalTo(-56);
        make.top.equalTo(self.descLab.mas_bottom).mas_offset(112);
        make.height.mas_equalTo(50);
    }];
}

#pragma mark - lazy
- (void)setNavi {
    // 关闭侧滑
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionDisable;
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor clearColor] showLine:NO];
    self.hidesNavigationBar = YES;
    // 返回
    UIButton *backBtn = [UIButton new];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.left.offset(0);
        make.width.mas_equalTo(62);
        make.height.mas_equalTo(22);
    }];

}
-(UIButton *)sureBtn{
    if (!_sureBtn) {
        _sureBtn = [UIButton new];
        [_sureBtn setTitle:@"提交成功" forState:UIControlStateNormal];
        [_sureBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _sureBtn.titleLabel.font = GCFont_Regular(22);
        _sureBtn.userInteractionEnabled = NO;
        [_sureBtn setImage:[GCRoomModuleService imageNamed:@"room_reviewing_icon"] forState:0];
    }
    return _sureBtn;
}
-(UILabel *)descLab{
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text4;
        _descLab.font = GCFont_Regular(14);
        _descLab.textAlignment = 1;
        _descLab.numberOfLines = 0;
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:@"创建房间申请提交成功\n请耐心等待运营审核，预计1-3天"];
        NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
        style.lineHeightMultiple = 1.22;
        attr.yy_paragraphStyle = style;
        attr.yy_alignment = NSTextAlignmentCenter;
        _descLab.attributedText = attr;
    }
    return _descLab;
}
-(UIButton *)backBtn{
    if (!_backBtn) {
        _backBtn = [UIButton new];
        [_backBtn setTitle:@"返回" forState:UIControlStateNormal];
        [_backBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_backBtn setBackgroundColor:GCColor_Main];
        _backBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_backBtn, 10);
        [_backBtn addTarget:self action:@selector(backClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    return _backBtn;
}

#pragma mark - event

// 点击返回
-(void)backClicked{
    // 需求：如果上一个页面是创建房间页面，直接跳过
    int index = (int)[[self.navigationController viewControllers]indexOfObject:self];
    GCLog(@"%@",self.navigationController.viewControllers);
    if (index - 1 > 0) {
        GCLog(@"%@",[self.navigationController.viewControllers objectAtIndex:index - 1]);
        if ([[self.navigationController.viewControllers objectAtIndex:index - 1] isKindOfClass:NSClassFromString(@"QX9_GCCreateAudioPlayRoomRootViewController_MY7")]) {
            if (index - 2 >= 0) {
                [self.navigationController popToViewController:[self.navigationController.viewControllers objectAtIndex:(index -2)] animated:YES];
                return;
            }
        }
    }
    [self.navigationController popViewControllerAnimated:YES];
}
@end
