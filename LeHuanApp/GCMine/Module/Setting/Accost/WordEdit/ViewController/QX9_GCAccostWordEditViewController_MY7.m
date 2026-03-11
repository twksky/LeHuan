//
//  GCAccostWordEditViewController.m
//  AFBrowser
//
//  Created by pst on 2022/5/11.
//

#import "QX9_GCAccostWordEditViewController_MY7.h"
#import "GCPublic.h"

#import "GCMineEditInfoTextView.h"
#import "UIView+Gradient.h"

@interface QX9_GCAccostWordEditViewController_MY7 ()
/** 保存按钮 */
@property (nonatomic, strong) UIButton *rightBtn;
/** 文本view */
@property (nonatomic, strong) GCMineEditInfoTextView *editView;
@end

@implementation QX9_GCAccostWordEditViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
}
#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = GCColor_Background;
    [self fmakeTfunc:@"文字搭讪编辑"];
    [self setNavBtn];
    [self editView];
}
#pragma mark - lazy
// 导航栏按钮
-(void)setNavBtn{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"立即保存" forState:UIControlStateNormal];
    [btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    btn.titleLabel.font = Fnt(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
  //  UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
   // self.rightBtn = btn;
   // self.navigationItem.rightBarButtonItem = rightItem;
    
    [self.view addSubview:btn];
    
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-SafeArea_H-50);
        make.left.offset(30);
        make.right.offset(-30);
        make.height.equalTo(@(54));
    }];
    GCViewRadius(btn, 27);
    UIColor *color1 = Color(@"#FF4868");
    UIColor *color2 = Color(@"#FE53B0");
    [btn setupGradientViewUpDownWithColors:@[color1,color2]];
}
// 文本view
-(GCMineEditInfoTextView *)editView{
    if (!_editView) {
        _editView = [[GCMineEditInfoTextView alloc] initWithFrame:CGRectZero text:self.accostWord placeholdString:@"请填写搭讪语，审核后生效" maxTextLength:50];
        [self.view addSubview:_editView];
        CGFloat offsetX = 10;
        _editView.backgroundColor = [UIColor whiteColor];
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.height.mas_equalTo(160 + 30);
        }];
        
        
        GCViewRadius(_editView, 10);
    }
    return _editView;
}
#pragma mark - action
// 保存
-(void)rightClicked{
    [self.view endEditing:YES];
    NSString *text = [self.editView getInputString];
    if (!text.length) {
        [Global_lh_Current_VC.view showmsg:(@"请先填写自定义搭讪语")];
        return;
    }
    // 请求更新搭讪语
    [self requestUpdateAccostWithContent:text];
}
#pragma mark -- 接口
// 请求更新搭讪语
-(void)requestUpdateAccostWithContent:(NSString *)content{
    WeakSelf(self);
    self.rightBtn.enabled = NO;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [self.navigationController popViewControllerAnimated:YES];
            //MWToast.priority(MWToastPriorityConcurrence).showMsg(@"自定义搭讪语已上传，等待审核中");
        }
        self.rightBtn.enabled = YES;
    }]updateAccostWithOperateType:self.accostWord.length ? GCOperateTypeUpdate : GCOperateTypeInsert accostType:GCAccostTypeWord content:content duration:0];
}


@end
