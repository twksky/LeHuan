//
//  GCUploadLogViewController.m
//  GCMine
//
//  Created by xqh on 2022/6/1.
//

#import "QX9_GCUploadLogViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCApi+Public.h>
#import <GCPublic/GCApi+Mine.h>
#import <YYCategories/NSDate+YYAdd.h>
#import "QX9_GCPlistInfo_MY7.h"

//static NSString *serviceQQ = @"800181762";
static NSString *serviceQQUrl = @"https://wpa1.qq.com/cIcTxn86?_type=wpa&qidian=true";

@interface QX9_GCUploadLogViewController_MY7 ()<UITextViewDelegate>

@property (nonatomic, strong) UITextView *textView;
///上传按钮
@property (nonatomic, strong) UIButton *uploadBtn;
///选择日期按钮
@property (nonatomic, strong) UIButton *selectBtn;
@property (nonatomic, strong) UIView *normalBgView;

@property (nonatomic, strong) UIView *uploadingBgView;
@property (nonatomic, strong) UIView *progressView;
///百分比
@property (nonatomic, strong) UILabel *progressLab;
///上传提示，正在上传中。。。 上传成功！
@property (nonatomic, strong) UILabel *progressTipLab;
///所有日志文件路径
@property (nonatomic, strong) NSArray *dataSource;
///选中的时间 yyyy-MM-dd
@property (nonatomic, copy) NSString *selectedDateStr;
///选中的文件路径
@property (nonatomic, copy) NSString *selectedFilePath;


@end

@implementation QX9_GCUploadLogViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self initNavigationItemWithTitle:@"上传错误报告" backgroundColor:nil showLine:NO];
    UIImageView * appIcon = [UIImageView new];
    
    appIcon.image = [UIImage imageNamed:@"AppIcon"];
    appIcon.layer.cornerRadius = 13;
    appIcon.clipsToBounds = YES;
    [self.view addSubview:appIcon];
    [appIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(52);
        make.centerX.offset(0);
        make.top.offset(NaviBar_H + 19);
    }];

    [self configNormalView];
    [self configUploadingView];
    
    [MWMarsLog appenderFlush];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    self.dataSource = [MWMarsLog getAllLogFile];
    GCLog(@"logs = %@",self.dataSource);

}

- (void)configNormalView {
    
    
    self.normalBgView = [UIView new];
    [self.view addSubview:self.normalBgView];
    [self.normalBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.offset(0);
        make.top.offset(NaviBar_H + 83);
    }];
    
    
    [self.normalBgView addSubview:self.textView];
    CGSize s = [self.textView sizeThatFits:CGSizeMake(Screen_W-32*2, MAXFLOAT)];
    [self.textView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(24);
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(ceilf(s.height));
    }];
    
    UIImageView *imgV = [UIImageView new];
    [imgV setImage:[GCModuleService imageNamed:@"icon_arrow_right_gray"]];
    [self.normalBgView addSubview:imgV];
    [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-32);
        make.width.height.mas_equalTo(22);
        make.top.equalTo(self.textView.mas_bottom).offset(54);
    }];

    self.selectBtn = [UIButton new];
    [self.selectBtn setTitle:@"选择发生错误的日期" forState:UIControlStateNormal];
    [self.selectBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    self.selectBtn.titleLabel.font = GCFont_Regular(16);
    [self.selectBtn setContentHorizontalAlignment:UIControlContentHorizontalAlignmentLeft];
    [self.selectBtn addTarget:self action:@selector(showPickerView) forControlEvents:UIControlEventTouchUpInside];
    [self.normalBgView addSubview:self.selectBtn];
    [self.selectBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(32);
        make.height.mas_equalTo(20);
        make.right.equalTo(imgV.mas_left);
        make.centerY.equalTo(imgV.mas_centerY);
    }];
    
    
    UIView *line = [UIView new];
    line.backgroundColor = GCColorFromString(@"#EEEEEF");
    [self.normalBgView addSubview:line];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.selectBtn.mas_bottom).offset(18);
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(2);
    }];
    
    self.uploadBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.uploadBtn setTitle:@"上传错误报告" forState:UIControlStateNormal];
    [self.uploadBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.uploadBtn.titleLabel.font = GCFont_Regular(16);
    [self.uploadBtn setBackgroundColor:GCColor_Red_Disable];
    [self.uploadBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
    [self.normalBgView addSubview:self.uploadBtn];
    [self.uploadBtn addTarget:self action:@selector(uploadAction:) forControlEvents:UIControlEventTouchUpInside];
    self.uploadBtn.enabled = NO;
    [self.uploadBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(line.mas_bottom).offset(33);
        make.height.mas_equalTo(44);
        make.left.offset(16);
        make.right.offset(-16);
    }];
}

- (void)configUploadingView {
    self.uploadingBgView = [UIView new];
    self.uploadingBgView.hidden = YES;
    [self.view addSubview:self.uploadingBgView];
    [self.uploadingBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.offset(0);
        make.top.offset(NaviBar_H + 83);
    }];
    
    UIView *progressBg = [UIView new];
    progressBg.backgroundColor = GCColorFromString(@"#EEEEEF");
    [progressBg roundCornerRadius:4 borderWidth:0 borderColor:nil];
    [self.uploadingBgView addSubview:progressBg];
    [progressBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(93);
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(8);
    }];
    
    self.progressView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 8)];
    self.progressView.backgroundColor = GCColor_Red;
    [self.progressView roundCornerRadius:4 borderWidth:0 borderColor:nil];
    [progressBg addSubview:self.progressView];
    
    self.progressTipLab = [UILabel new];
    self.progressTipLab.textColor = GCColor_Text1;
    self.progressTipLab.font = GCFont_Regular(12);
    self.progressTipLab.text = @"正在上传中...";
    [self.uploadingBgView addSubview:self.progressTipLab];
    [self.progressTipLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(-10);
        make.top.equalTo(progressBg.mas_bottom).offset(16);
    }];
    
    self.progressLab = [UILabel new];
    self.progressLab.textColor = GCColor_Red;
    self.progressLab.font = GCFont_Regular(12);
    self.progressLab.text = @"0%";
    [self.uploadingBgView addSubview:self.progressLab];
    [self.progressLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.progressTipLab.mas_right);
        make.top.equalTo(progressBg.mas_bottom).offset(16);
    }];

}

-(void)showPickerView{
    
    NSMutableArray *dateDatas = [NSMutableArray new];
    for (NSString *filePath in self.dataSource) {
        NSString *fileName = [[filePath lastPathComponent] stringByDeletingPathExtension];
        NSString *dateStr = [fileName stringByReplacingOccurrencesOfString:@"xLog_" withString:@""];
        NSDate * date = [NSDate dateWithString:dateStr format:@"yyyyMMdd"];
        NSString *finalStr = [date stringWithFormat:@"yyyy-MM-dd"];
        [dateDatas addObject:finalStr];
    }

    WeakSelf(self);
    [MWAlerter alertSinglePickerTitle:@"选择日期" rightTitle:@"确定" dataSourceArr:dateDatas selectString:self.selectedDateStr.length ? self.selectedDateStr : dateDatas[0] selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        weakself.selectedDateStr = selectString;
        [weakself.selectBtn setTitle:selectString forState:UIControlStateNormal];
        weakself.uploadBtn.enabled = YES;
        [weakself.uploadBtn setBackgroundColor:GCColor_Red];
        weakself.selectedFilePath = [weakself.dataSource objectAtIndex:[dateDatas indexOfObject:selectString]];
    }];
}

- (void)uploadAction:(UIButton *)sender {
    self.normalBgView.hidden = YES;
    self.uploadingBgView.hidden = NO;
    
    MWToast *toast = MWToast.showHud();

    WeakSelf(self);
    [GCApi uploadLogWithFilePath:self.selectedFilePath dateString:self.selectedDateStr progress:^(float progress) {
        [weakself updateProgress:progress];
    } completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                [toast hide];
                if (response.isSuccess) {
                    weakself.progressTipLab.text = @"上传成功!";
                    [MWAlerter alertTitle:@"上传成功" msg:@"您已成功上传错误日志" leftTitle:nil leftAction:nil rightTitle:@"返回个人中心" rightAction:^(MWAlerter *alerter) {
                        [weakself.navigationController popToRootViewControllerAnimated:YES];
                    } hideWhenTouchOutside:NO];
                } else {
                    MWToast.showMsg(@"上传失败，请重试");
                }
            }] uploadLogWithUrl:response.data];
        } else {
            [toast hide];
            MWToast.showMsg(@"上传失败，请重试");
            weakself.normalBgView.hidden = NO;
            weakself.uploadingBgView.hidden = YES;
        }
    }];
    
}

- (void)updateProgress:(float)progress {
    if (progress > 1.01) {

        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        GCLog(@"progressView superview width = %f",self.progressView.superview.width);
//        self.progressView.width = self.progressView.superview.width * MIN(progress, 1.0);
//        if (progress > 0.99) {
//            [self.progressView mas_updateConstraints:^(MASConstraintMaker *make) {
//                make.width.equalTo(self.progressView.superview.mas_width);
//            }];
//        } else {
//            [self.progressView mas_updateConstraints:^(MASConstraintMaker *make) {
//                make.width.equalTo(self.progressView.superview.mas_width).multipliedBy(progress);
//            }];
//        }
        self.progressView.width = self.progressView.superview.width * progress;

        self.progressLab.text = [NSString stringWithFormat:@"%.0f%@",progress*100,@"%"];
    });
}


#pragma mark -

- (UITextView *)textView{
    if (!_textView) {
        _textView = [UITextView new];
        _textView.editable = NO;
        _textView.font = GCFont_Regular(14);
        _textView.textColor = GCColor_Text1;
        _textView.delegate = self;
        _textView.scrollEnabled = NO;
        
        NSString *originStr = [NSString stringWithFormat:@"使用%@的过程中，如发生异常或闪退，请选择发生问题的时间后，点击上传错误报告按钮。\n报告中仅包含所选日期内的%@app的故障记录、技术数据及其他必要的系统信息，不包含任何聊天记录，请放心上传。\n为了更好的解决您的问题，请联系客服后再进行上传。\n",kAppName,kAppName];

        NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc]init];
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc]initWithString:originStr attributes:@{NSFontAttributeName:GCFont_Regular(14),NSForegroundColorAttributeName:GCColor_Text1,NSParagraphStyleAttributeName:style}];
        
//        NSAttributedString *numStr = [[NSAttributedString alloc] initWithString:serviceQQ attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(14)}];
        NSAttributedString *numStr = [[NSAttributedString alloc] initWithString:@"联系客服" attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(14)}];
        [attributedString insertAttributedString:numStr atIndex:originStr.length];
        NSString *valueString = [[NSString stringWithFormat:@"serviceCall://%@",serviceQQUrl] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
        [attributedString addAttribute:NSLinkAttributeName value:valueString range:NSMakeRange(originStr.length, numStr.length)];
        //链接NSLinkAttributeName颜色
        _textView.linkTextAttributes = @{NSForegroundColorAttributeName:GCColor_Red};
        _textView.attributedText =  attributedString;
    }
    return _textView;
}

#pragma mark -- UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange{
    if ([URL.scheme isEqual:@"serviceCall"]) {
//        UIViewController * vc = [GCModuleService getWkWebViewControllerWihtUrl:serviceQQUrl];
//        [[GoChat currentVc].navigationController pushViewController:vc animated:YES];
        [GCMineModuleService pushCustomerServiceViewController];
        return NO;
    }
    return YES;;
}

@end
