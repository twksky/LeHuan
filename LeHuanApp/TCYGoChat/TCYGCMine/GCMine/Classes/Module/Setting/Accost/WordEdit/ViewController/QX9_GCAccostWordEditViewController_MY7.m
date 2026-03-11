//
//  GCAccostWordEditViewController.m
//  AFBrowser
//
//  Created by pst on 2022/5/11.
//

#import "QX9_GCAccostWordEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "TCYGCMineEditInfoTextView.h"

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
    [self initNavigationItemWithTitle:@"文字搭讪编辑" backgroundColor:[UIColor whiteColor] showLine:NO];
    [self setNavBtn];
    [self editView];
}
#pragma mark - lazy
// 导航栏按钮
-(void)setNavBtn{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"保存" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Main forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Regular(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;
}
// 文本view
-(GCMineEditInfoTextView *)editView{
    if (!_editView) {
        _editView = [[GCMineEditInfoTextView alloc] initWithFrame:CGRectZero text:self.model.content placeholdString:@"请填写搭讪语，审核后生效" maxTextLength:50];
        [self.view addSubview:_editView];
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.right.equalTo(self.view);
            make.height.mas_equalTo(160 + 30);
        }];
    }
    return _editView;
}
#pragma mark - action
// 保存
-(void)rightClicked{
    [self.view endEditing:YES];
    NSString *text = [self.editView getInputString];
    if (!text.length) {
        MWToast.showMsg(@"请先填写自定义搭讪语");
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
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [self.navigationController popViewControllerAnimated:YES];
            MWToast.priority(MWToastPriorityConcurrence).showMsg(@"自定义搭讪语已上传，等待审核中");
        }
        self.rightBtn.enabled = YES;
    }]updateAccostWithOperateType:self.model.content.length ? GCOperateTypeUpdate : GCOperateTypeInsert accostType:GCAccostTypeWord content:content rid:self.model.rId duration:0];
}


@end
