//
//  GCSomeConfigVC.m
//  GCMine
//
//  Created by xqh on 2022/4/22.
//

#import "QX9_GCSomeConfigVC_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCSomeConfigVC_MY7 ()

@end

@implementation QX9_GCSomeConfigVC_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = UIColor.whiteColor;
    self.title = @"config";
    
    [self configUI];
}

- (void)configUI {

    NSArray *arrTags = @[@"10000"];
    NSMutableDictionary *dicConfig = [NSMutableDictionary dictionaryWithDictionary:[NSUserDefaults.standardUserDefaults valueForKey:@"someConfigUserDef"]];
    if (!dicConfig) {
        for (NSString *strTag in arrTags) {
            [dicConfig setValue:@(0) forKey:strTag];
        }
        [NSUserDefaults.standardUserDefaults setValue:dicConfig.copy forKey:@"someConfigUserDef"];
    } else {
        for (NSString *strTag in arrTags) {
            if (![dicConfig.allKeys containsObject:strTag]) {
                [dicConfig setValue:@(0) forKey:strTag];
            }
        }
        [NSUserDefaults.standardUserDefaults setValue:dicConfig.copy forKey:@"someConfigUserDef"];
    }
    NSInteger height = 50;
    int idx = 0;
    for (NSString *str in dicConfig.allKeys) {
        UIView *subV = [self configLabAndSwithWithStr:[str integerValue] andIsOn:[[dicConfig objectForKey:str] boolValue]];
        [subV setFrame:CGRectMake(0, NaviBar_H + idx * height, Screen_W, height)];
        idx ++ ;
    }
}

- (UIView *)configLabAndSwithWithStr:(NSInteger)configTag andIsOn:(BOOL)isOn {
    UIView *viewBg = [[UIView alloc] init];
    [self.view addSubview:viewBg];
    
    UILabel *lab = [UILabel new];
    [viewBg addSubview:lab];
    
    UISwitch *swi = [[UISwitch alloc] init];
    [swi setOn:isOn];
    swi.tag = configTag;
    [swi addTarget:self action:@selector(configChange:) forControlEvents:UIControlEventValueChanged];
    [viewBg addSubview:swi];
    
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(viewBg.mas_left).offset(10);
        make.centerY.equalTo(viewBg.mas_centerY);
    }];
    
    [swi mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(lab.mas_right).offset(10);
        make.centerY.equalTo(lab.mas_centerY);
    }];
    
    switch (configTag) {
        case 10000:{
            lab.text = @"不进审核环境";
        }
            break;
//        case 10001:
//            lab.text = @"截屏通知";
        default:
            break;
    }
    return viewBg;
}

- (void)configChange:(UISwitch *)swi {
    NSDictionary *dicConfig = [NSUserDefaults.standardUserDefaults valueForKey:@"someConfigUserDef"];
    NSMutableDictionary *dicMulConfig = [NSMutableDictionary dictionaryWithDictionary:dicConfig];
    [dicMulConfig setValue:@(swi.isOn) forKey:[NSString stringWithFormat:@"%ld",(long)swi.tag]];
    [NSUserDefaults.standardUserDefaults setValue:dicMulConfig.copy forKey:@"someConfigUserDef"];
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
