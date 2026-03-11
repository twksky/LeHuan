//
//  GCViewController.m
//  GCSocket
//
//  Created by Alfie on 01/17/2022.
//  Copyright (c) 2022 Alfie. All rights reserved.
//

#import "GCViewController.h"
#import <GCSocket/GCSocketIO.h>
@interface GCViewController ()

@end

@implementation GCViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    GCSocketIO.new;
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
