package com.vibemusic.model;

import java.io.Serializable;

/**
 * 状态变更日志实体类
 */
public class StateChangeLog implements Serializable {
    private static final long serialVersionUID = 1L;

    /**
     * 日志ID
     */
    private String id;

    /**
     * 变更类型
     */
    private String changeType;

    /**
     * 变更前状态
     */
    private String beforeState;

    /**
     * 变更后状态
     */
    private String afterState;

    /**
     * 操作时间
     */
    private long operationTime;

    /**
     * 操作IP
     */
    private String operationIp;

    /**
     * 操作设备
     */
    private String operationDevice;

    /**
     * 备注信息
     */
    private String remark;

    // getter和setter方法
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getChangeType() {
        return changeType;
    }

    public void setChangeType(String changeType) {
        this.changeType = changeType;
    }

    public String getBeforeState() {
        return beforeState;
    }

    public void setBeforeState(String beforeState) {
        this.beforeState = beforeState;
    }

    public String getAfterState() {
        return afterState;
    }

    public void setAfterState(String afterState) {
        this.afterState = afterState;
    }

    public long getOperationTime() {
        return operationTime;
    }

    public void setOperationTime(long operationTime) {
        this.operationTime = operationTime;
    }

    public String getOperationIp() {
        return operationIp;
    }

    public void setOperationIp(String operationIp) {
        this.operationIp = operationIp;
    }

    public String getOperationDevice() {
        return operationDevice;
    }

    public void setOperationDevice(String operationDevice) {
        this.operationDevice = operationDevice;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    @Override
    public String toString() {
        return "StateChangeLog{" +
                "id='" + id + '\'' +
                ", changeType='" + changeType + '\'' +
                ", beforeState='" + beforeState + '\'' +
                ", afterState='" + afterState + '\'' +
                ", operationTime=" + operationTime +
                ", operationIp='" + operationIp + '\'' +
                ", operationDevice='" + operationDevice + '\'' +
                ", remark='" + remark + '\'' +
                '}';
    }
}