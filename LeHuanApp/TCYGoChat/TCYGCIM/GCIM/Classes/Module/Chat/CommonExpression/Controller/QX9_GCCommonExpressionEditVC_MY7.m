//
//  GCCommonExpressionEditVC.m
//  GCIM
//
//  Created by xqh on 2022/2/12.
//

#import "QX9_GCCommonExpressionEditVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

#import <AFModule/AFTextModule.h>


@interface QX9_GCCommonExpressionEditVC_MY7 ()<UITextViewDelegate>

@property (nonatomic, strong) UITextView *textV;
/// 0/20
@property (nonatomic, strong) UILabel *rightBottomLab;
@property (nonatomic, strong) UILabel *placeholderLb;

@property (nonatomic, strong) UIButton *rightBtn;
@end

@implementation QX9_GCCommonExpressionEditVC_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    self.view.backgroundColor = GCColor_Background;
    
    [self initNavigationItemWithTitle:@"" backgroundColor:UIColor.whiteColor showLine:NO];

    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    title.text = @"自定义常用语";
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
        
    self.rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.rightBtn setTitle:@"保存" forState:UIControlStateNormal];
    [self.rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    [self.rightBtn setTitleColor:[GCColor_Red colorWithAlphaComponent:.3] forState:UIControlStateDisabled];
    self.rightBtn.titleLabel.font = GCFont_Regular(16);
    [self.rightBtn addTarget:self action:@selector(addCommon:) forControlEvents:UIControlEventTouchUpInside];
    self.rightBtn.enabled = NO;
    [self.navigationView addSubview:self.rightBtn];
    [self.rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.right.offset(-20);
    }];

    UIButton *backBtn = [UIButton new];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.left.offset(0);
        make.width.mas_equalTo(62);
        make.height.mas_equalTo(22);
    }];

    [self configSubview];
    
}

- (void)configSubview {
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, NaviBar_H + 10, Screen_W, 120)];
    bgView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:bgView];
    
    self.textV = [[UITextView alloc] initWithFrame:CGRectMake(14, 26 - 8, bgView.width - 28, bgView.height - 52+8)];
    self.textV.font = GCFont_Regular(16);
    self.textV.delegate = self;
    self.textV.module.maxLenght = 50;
    self.textV.returnKeyType = UIReturnKeyDone;
    [bgView addSubview:self.textV];
//    [self.textV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.edges.equalTo(bgView).insets(UIEdgeInsetsMake(14, 26, 14, 26));
//    }];
    
    [self.textV addSubview:self.placeholderLb];
    [self.placeholderLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(5);
        make.top.offset(8);
    }];
    
    self.rightBottomLab = UILabel.new;
    self.rightBottomLab.font = GCFont_Regular(14);
    self.rightBottomLab.textColor = GCColor_Text3;
    self.rightBottomLab.text = @"0/50";
    [self.view addSubview:self.rightBottomLab];
    [self.rightBottomLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.equalTo(bgView.mas_bottom).offset(8);
    }];
}

- (UILabel *)placeholderLb {
    if (!_placeholderLb) {
        _placeholderLb = [UILabel new];
        _placeholderLb.textColor = GCColor_Text4;
        _placeholderLb.font = GCFont_Regular(16);
        _placeholderLb.text = @"请输入要自定义的常用语";

    }
    return _placeholderLb;
}

#pragma mark - text view delegate

- (void)textViewDidChange:(UITextView *)textView {
    
    NSString *string = [textView.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    string = [string stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    string = [string stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    string = [string stringByReplacingOccurrencesOfString:@"\r\n" withString:@""];
    self.placeholderLb.hidden = string.length;
    self.rightBottomLab.text = [NSString stringWithFormat:@"%ld/50",(long)textView.text.length];

    self.rightBtn.enabled = string.length;
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([text isEqualToString:@"\r\n"] ||
        [text isEqualToString:@"\n"] ||
        [text isEqualToString:@"\t"]) {
        return NO;
    }

    NSString *strText = text;
    strText = [strText stringByReplacingOccurrencesOfString:@"\r\n" withString:@""];
    strText = [strText stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    strText = [strText stringByReplacingOccurrencesOfString:@"\t" withString:@""];
    
    if (![strText isEqualToString:text]) {
        self.textV.text = strText;
        return NO;
    }
    
    
    self.rightBottomLab.text = [NSString stringWithFormat:@"%ld/50",(long)textView.text.length];
    return YES;
}

#pragma mark - action

- (void)addCommon:(UIButton *)sender {
    
//
//    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_CommonExpressionDidChange object:self.textV.text];
//    [self.navigationController popViewControllerAnimated:YES];
    
    
    NSDictionary * param = @{
        @"operate":@(1),
        @"content":self.textV.text
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_CommonExpressionDidChange object:self.textV.text];
            [self.navigationController popViewControllerAnimated:YES];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_CustomWord)] SOCKET];
    
}

- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
