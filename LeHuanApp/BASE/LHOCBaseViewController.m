//
//  LHOCBaseViewController.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

#import "LHOCBaseViewController.h"
#import "NerdyUI.h"
#import "LeHuanApp-Swift.h"

@interface LHOCBaseViewController ()
@property (nonatomic, assign) BOOL isback;
@property (nonatomic, assign) CGFloat f48;
@property (nonatomic, assign) CGFloat f40;
@property (nonatomic, assign) CGFloat f44;
@property (nonatomic, assign) CGFloat f80;
@property (nonatomic, strong) UIImageView *findexbg;
@end

@implementation LHOCBaseViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor whiteColor];
    _f48 = 48;
    _f40 = 40;
    _f44 = 44;
    _f80 = 80;
    
//    self.findexbg = [[UIImageView alloc] initWithImage:Img(@"f_index_bg")];
//    self.findexbg.contentMode = UIViewContentModeScaleToFill;
//    self.findexbg.frame = CGRectMake(0, 0, self.view.w, self.view.h);
//    [self.view addSubview:self.findexbg];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
}

-(void)fmakeClearTfunc:(NSString *)title{
    [self fmakeTfunc:[title localized]];
    self.basennn.backgroundColor = [UIColor clearColor];
}

-(void)fmakeTfunc:(NSString *)title{
    self.basennn = View.xywh(0,0,fScreenWidth,SafeAreaTopHeight).bgColor(@"#FFFFFF").onClick(^(UIView *v){
        
    });
    self.basettt = Label.xywh(_f80,SafeAreaTopHeight-_f44,fScreenWidth-_f80*2,_f44).fnt(@18).color(@"#333333");
    self.basettt.textAlignment = NSTextAlignmentCenter;
    self.basettt.text = title;
//    self.basebbb = Button.xywh(0,SafeAreaTopHeight-_f44,_f80,_f44).str([@"返回" localized]).onClick(^(UIButton *btn){
//        [self lhBackFunc];
//    });
    self.basebbb = Button.xywh(0,SafeAreaTopHeight-_f44,_f80,_f44).img(@"lh_back_ic").highImg(@"lh_back_ic").onClick(^(UIButton *btn){
        [self lhBackFunc];
    });
    [self.basebbb setImageEdgeInsets:UIEdgeInsetsMake(12, 16, 10, 38)];
    
    self.basettt.backgroundColor = [UIColor clearColor];
    if (self.navigationController.childViewControllers.count>1) {
        self.isback = YES;
    }else{
        self.isback = NO;
    }
    self.basebbb.hidden = !self.isback;
    
    [self.basennn insertSubview:self.basettt atIndex:0];
    [self.basennn insertSubview:self.basebbb atIndex:0];
    [self.view addSubview:self.basennn];
}

-(void)setBasenext:(UIButton *)basenext{
    if (basenext.str) {
        [basenext sizeToFit];
        _basenext = basenext;
        _basenext.xywh(fScreenWidth-(basenext.w>_f48?basenext.w:_f48)-6,self.basennn.h-_f44,(basenext.w>_f48?basenext.w:_f48),_f44);
        _basenext.backgroundColor = [UIColor clearColor];
        _basenext.contentMode = UIViewContentModeScaleAspectFit;
        [self.basennn insertSubview:_basenext atIndex:0];
    }else{
        _basenext = basenext;
        _basenext.xywh(fScreenWidth-_f48,self.basennn.h-_f44,_f48,_f44);
        _basenext.backgroundColor = [UIColor clearColor];
        _basenext.contentMode = UIViewContentModeScaleAspectFit;
        [self.basennn insertSubview:_basenext atIndex:0];
    }
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

-(void)lhBackFunc{
    [Global_LH_Windows endEditing:YES];
    if (self.navigationController.childViewControllers.count <= 1) {
        //主VC
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}

-(void)dealloc{
    NSLog(@"dealloc - %@",NSStringFromClass([self class]));
}

/*
#pragma mark - basennn

// In a storyboard-based application, you will often want to do a little preparation before basennn
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

-(void)configView{
    [self mainLab];
    [self subLab];
}

/** 主标题 */
-(UILabel *)mainLab{
    if (!_mainLab) {
        _mainLab = [UILabel new];
        _mainLab.textColor = Color(@"47,47,47");
        _mainLab.font = Fnt(@24);
        [self.view addSubview:_mainLab];
        [_mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.top.mas_equalTo(42+SafeAreaTopHeight);
            make.height.mas_equalTo(42);
        }];
    }
    return _mainLab;
}
/** 副标题 */
-(UILabel *)subLab{
    if (!_subLab) {
        _subLab = [UILabel new];
        _subLab.textColor = Color(@"182,182,182");
        _subLab.font = Fnt(14);
        [self.view addSubview:_subLab];
        [_subLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.top.equalTo(self.mainLab.mas_bottom).mas_offset(4);
            make.height.mas_equalTo(20);
        }];
    }
    return _subLab;
}

@end
