#ifndef TODOMODEL_H
#define TODOMODEL_H

#include <QAbstractListModel>
#include <QModelIndex>
#include <QtQmlIntegration/qqmlintegration.h>

#include <QTimer>


#include "todoitem.h"

class QDateTime;

class TodoModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(TodoItem *activeItem READ activeItem NOTIFY activeItemChanged FINAL)
    Q_PROPERTY(bool paused READ paused WRITE setPaused NOTIFY pausedChanged FINAL)
    Q_PROPERTY(long long pausedTime READ pausedTime WRITE setPausedTime NOTIFY pausedTimeChanged FINAL)
    Q_PROPERTY(long long totalTimeLeft READ totalTimeLeft NOTIFY totalTimeLeftChanged FINAL)
    Q_PROPERTY(QDateTime finishDate READ finishDate NOTIFY finishDateChanged FINAL)
    QML_ELEMENT
    QML_UNCREATABLE("Managed by GlobalState.h")

public:
    explicit TodoModel(QObject *parent = nullptr);

    // delete copy constuctor: TodoItems will be in a weird linked unsafe state
    TodoModel(const TodoModel &) = delete;
    TodoModel &operator=(const TodoModel &) = delete;

    enum Roles { ItemRole = Qt::UserRole, ActiveRole, BlocklistIndexRole };
    Q_ENUM(Roles);

    // Basic functionality:
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;

    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;

    // Editable:
    bool setData(const QModelIndex &index, const QVariant &value, int role = Qt::EditRole) override;

    Qt::ItemFlags flags(const QModelIndex &index) const override;

    virtual QHash<int, QByteArray> roleNames() const override;

    TodoItem *activeItem() const;
    bool paused() const;
    bool setPaused(bool value);
    long long pausedTime();
    void setPausedTime(long long value); // TODO: move simple setters getters into header

    long long totalTimeLeft() const;

    QDateTime finishDate() const; // TODO: time left and finish date should be *per project* (but projects don't exist)


    QJsonObject serialize() const;
    void deserialize(const QJsonObject& json);

signals:
    void activeItemChanged();
    void pausedChanged();
    void pausedTimeChanged();
    void activeBlocklistChanged(QModelIndex idx);

    void totalTimeLeftChanged();

    void finishDateChanged();

public slots:
    void appendItem();
    void removeCompletedItems();
    bool moveItem(int fromIndex, int toIndex);

private:
    QVector<TodoItem *> m_list; // TodoItems are parented so no destructor needed
    QPersistentModelIndex m_activeIndex;
    QTimer m_timer;
    bool m_paused{false};
    long long m_pausedTime{0};
    long long m_pausedLastResetTime{0};

    void updatePausedTime();
    void resetPausedTime();
    void updateTimer();
};

#endif // TODOMODEL_H
