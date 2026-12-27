# Final Project: Embedded Gesture Recognition System Using Raspberry Pi Zero W

## Resources (Hardware)

- Raspberry Pi Zero W (target embedded Linux platform)
- MPU6050 sensor module (3-axis accelerometer and gyroscope)
- Breadboard and jumper wires (hardware prototyping)
- 32 GB MicroSD card (system image and data storage)
- Micro-USB power supply (development and testing)
- Battery and power management module (portable operation)
- LEDs and resistors (gesture recognition feedback)

## Project Overview

Development of a standalone, wearable gesture recognition system based on the Raspberry Pi Zero W. An MPU6050 motion sensor continuously captures six-axis motion data (acceleration and angular velocity), which is processed locally by a lightweight machine learning model to recognize predefined hand and arm gestures.

The system will run a custom embedded Linux image built using Buildroot. The implementation will focus on hardware integration, sensor data acquisition, efficient data processing and local machine learning inference under the resource constraints of the Raspberry Pi Zero W.

The objective is to develop an end-to-end embedded system, from hardware interfacing and Linux system configuration to real-time gesture classification and application-level feedback, without relying on cloud services.

## Main Objectives

- Build a customized embedded Linux system using Buildroot.
- Integrate the MPU6050 sensor through the Linux I2C interface.
- Implement sensor data acquisition and processing in C/C++.
- Develop a data collection and preprocessing pipeline.
- Train and evaluate lightweight gesture classification models using Python.
- Deploy the selected model for local inference on the Raspberry Pi.
- Implement an application that triggers actions based on recognized gestures.
- Evaluate recognition accuracy, inference latency and system resource consumption.

## Technologies

- **Embedded Linux:** Buildroot, Linux kernel, device tree
- **Hardware interfaces:** I2C, GPIO
- **Programming:** C/C++, Python
- **Machine Learning:** NumPy, scikit-learn, lightweight neural networks
- **Deployment:** Native C/C++ inference

## Expected Outcome

A standalone wearable prototype running a customized embedded Linux system, capable of recognizing predefined gestures in real time. The project will demonstrate hardware integration, embedded Linux development, efficient sensor data processing and machine learning deployment on resource-constrained hardware.
