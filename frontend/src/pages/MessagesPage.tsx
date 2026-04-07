import React, { useState, useEffect, useRef, useCallback } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, Send, Users, MessageCircle, User, UserPlus, Check, X } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { useSocket } from '../contexts/SocketContext';
import { messageService, connectionService } from '../services';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '../components/ui/tabs';
import { ScrollArea } from '../components/ui/scroll-area';

function fmtTime(d: Date) {
  const now = new Date(); const diff = now.getTime() - new Date(d).getTime();
  if (diff < 86400000) return new Date(d).toLocaleTimeString('en-SG', { hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Singapore' });
  return new Date(d).toLocaleDateString('en-SG', { day: 'numeric', month: 'short', timeZone: 'Asia/Singapore' });
}

export default function MessagesPage() {
  const { connectionId } = useParams<{ connectionId?: string }>();
  const navigate = useNavigate();
  const { user } = useAuth();
  const { socket, joinConversation, refreshBadges } = useSocket();
  const [conversations, setConversations] = useState<any[]>([]);
  const [messages, setMessages] = useState<any[]>([]);
  const [messageText, setMessageText] = useState('');
  const [activeConv, setActiveConv] = useState<any | null>(null);
  const [tab, setTab] = useState('all');
  const [loading, setLoading] = useState(true);
  const [pendingRequests, setPendingRequests] = useState<any[]>([]);
  const [actingOnRequest, setActingOnRequest] = useState<string | null>(null);
  const messagesEndRef = useRef<HTMLDivElement>(null);

  const loadConversations = useCallback(async () => {
    try {
      const [convs, reqs] = await Promise.all([
        messageService.getConversations(),
        connectionService.getPendingRequests().catch(() => []),
      ]);
      setConversations(convs || []);
      setPendingRequests(reqs || []);
    } finally { setLoading(false); }
  }, []);

  useEffect(() => { loadConversations(); }, [loadConversations]);

  const openConversation = useCallback(async (conv: any) => {
    setActiveConv(conv);
    joinConversation(String(conv.id));
    const res = await messageService.getMessages(String(conv.id));
    setMessages((res.messages || []).map((m: any) => ({ ...m, isCurrentUser: String(m.senderId) === String(user?.id) })));
    await messageService.markAsRead(String(conv.id));
    setConversations(cs => cs.map(c => c.id === conv.id ? { ...c, unreadCount: 0 } : c));
    refreshBadges();
  }, [joinConversation, user]);

  useEffect(() => {
    if (connectionId && conversations.length > 0 && String(activeConv?.id) !== connectionId) {
      const conv = conversations.find(c => String(c.id) === connectionId);
      if (conv) openConversation(conv);
    }
  }, [connectionId, conversations, openConversation, activeConv]);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  // Listen for new messages via WebSocket
  useEffect(() => {
    if (!socket || !activeConv) return;
    const handler = (msg: any) => {
      if (String(msg.connectionId) === String(activeConv.id)) {
        setMessages(prev => {
          const incomingId = msg.id ?? msg.messageId;
          if (incomingId && prev.some(m => (m.id ?? m.messageId) === incomingId)) return prev;
          return [...prev, { ...msg, isCurrentUser: String(msg.senderId) === String(user?.id) }];
        });
        messageService.markAsRead(String(activeConv.id)).then(() => refreshBadges());
      } else {
        setConversations(cs => cs.map(c => String(c.id) === String(msg.connectionId)
          ? { ...c, unreadCount: (c.unreadCount || 0) + 1, lastMessage: [{ content: msg.content }] } : c));
      }
    };
    socket.on('message:new', handler);
    return () => { socket.off('message:new', handler); };
  }, [socket, activeConv, user]);

  // Listen for new incoming connection requests via WebSocket
  useEffect(() => {
    if (!socket) return;
    const handler = (req: any) => setPendingRequests(prev => [req, ...prev]);
    socket.on('connection:request', handler);
    return () => { socket.off('connection:request', handler); };
  }, [socket]);

  const handleAccept = async (req: any) => {
    setActingOnRequest(String(req.id));
    try {
      const result = await connectionService.acceptRequest(String(req.id));
      setPendingRequests(prev => prev.filter(r => r.id !== req.id));
      await loadConversations();
      if (result?.connection?.id) {
        const conv = conversations.find(c => String(c.id) === String(result.connection.id));
        if (conv) openConversation(conv);
        else setTab('all');
      }
    } finally { setActingOnRequest(null); }
  };

  const handleDecline = async (req: any) => {
    setActingOnRequest(String(req.id));
    try {
      await connectionService.declineRequest(String(req.id));
      setPendingRequests(prev => prev.filter(r => r.id !== req.id));
    } finally { setActingOnRequest(null); }
  };

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!messageText.trim() || !activeConv) return;
    const content = messageText.trim();
    setMessageText('');
    try {
      const msg = await messageService.sendMessage(String(activeConv.id), content);
      setMessages(prev => {
        if (prev.some(m => (m.id ?? m.messageId) === msg.id)) return prev;
        return [...prev, { ...msg, isCurrentUser: true }];
      });
    } catch (err) { setMessageText(content); }
  };

  const getConvName = (conv: any) => {
    const members = conv.members?.filter((m: any) => String(m.participantId) !== String(user?.id));
    if (conv.connectionType === 'GROUP' || conv.members?.length > 2) return conv.activity?.title || 'Group Chat';
    return members?.[0]?.participant?.name || `Neighbour (${conv.activity?.title || 'Activity'})`;
  };

  const getConvAvatar = (conv: any) => {
    const name = getConvName(conv);
    return `https://ui-avatars.com/api/?name=${encodeURIComponent(name)}&background=5661f6&color=fff&size=80`;
  };

  const allConvs = conversations;
  const privateConvs = conversations.filter(c => c.connectionType === 'PRIVATE');
  const groupConvs = conversations.filter(c => c.connectionType === 'GROUP');
  const filtered = tab === 'private' ? privateConvs : tab === 'groups' ? groupConvs : allConvs;
  const isRequestsTab = tab === 'requests';

  return (
    <div className="h-[calc(100vh-4rem)] flex bg-[#f5f5f7]">
      {/* Conversation list */}
      <div className={`${activeConv ? 'hidden md:flex' : 'flex'} w-full md:w-[380px] bg-white border-r flex-col`}>
        <div className="p-4 border-b">
          <h1 className="text-xl font-bold">Messages</h1>
          <p className="text-sm text-gray-500 mt-0.5">
            {isRequestsTab
              ? `${pendingRequests.length} pending request${pendingRequests.length !== 1 ? 's' : ''}`
              : `${filtered.length} conversation${filtered.length !== 1 ? 's' : ''}`}
          </p>
        </div>
        <Tabs value={tab} onValueChange={setTab} className="flex flex-col flex-1 min-h-0">
          <TabsList className="mx-4 mt-3 grid grid-cols-4">
            <TabsTrigger value="all" className="text-xs"><MessageCircle className="h-3.5 w-3.5 mr-1" />All</TabsTrigger>
            <TabsTrigger value="private" className="text-xs"><User className="h-3.5 w-3.5 mr-1" />Private</TabsTrigger>
            <TabsTrigger value="groups" className="text-xs"><Users className="h-3.5 w-3.5 mr-1" />Groups</TabsTrigger>
            <TabsTrigger value="requests" className="text-xs relative">
              <UserPlus className="h-3.5 w-3.5 mr-1" />Requests
              {pendingRequests.length > 0 && (
                <span className="absolute -top-0.5 -right-0.5 bg-red-500 text-white text-[9px] min-w-[14px] h-3.5 px-0.5 rounded-full flex items-center justify-center leading-none">
                  {pendingRequests.length}
                </span>
              )}
            </TabsTrigger>
          </TabsList>
          <TabsContent value={tab} className="flex-1 overflow-y-auto px-3 pb-3 mt-2">
            {loading ? (
              <div className="flex justify-center py-10"><div className="w-7 h-7 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>
            ) : isRequestsTab ? (
              pendingRequests.length === 0 ? (
                <div className="text-center py-12 space-y-3">
                  <div className="text-5xl">🤝</div>
                  <p className="text-gray-500 text-sm">No pending requests</p>
                </div>
              ) : pendingRequests.map(req => {
                const acting = actingOnRequest === String(req.id);
                return (
                  <div key={req.id} className="bg-gray-50 rounded-xl p-4 mb-2 space-y-3">
                    <div className="flex items-start gap-3">
                      <div className="w-11 h-11 rounded-full bg-[#5661f6]/20 flex items-center justify-center text-[#5661f6] font-semibold text-sm flex-shrink-0">
                        {req.sender?.planningArea?.[0] || '?'}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="font-semibold text-sm">Neighbour from {req.sender?.planningArea || 'Singapore'}</p>
                        <p className="text-xs text-gray-500 mt-0.5">
                          wants to connect over <span className="text-[#5661f6] font-medium">{req.activity?.title}</span>
                        </p>
                        {req.personalMessage && (
                          <p className="text-xs text-gray-600 mt-1.5 bg-white rounded-lg px-3 py-2 border border-gray-200 italic">
                            "{req.personalMessage}"
                          </p>
                        )}
                        <p className="text-xs text-gray-400 mt-1.5">{fmtTime(new Date(req.createdAt))}</p>
                      </div>
                    </div>
                    <div className="flex gap-2">
                      <button onClick={() => handleAccept(req)} disabled={acting}
                        className="flex-1 flex items-center justify-center gap-1.5 py-2 bg-green-500 text-white text-xs font-semibold rounded-lg hover:bg-green-600 disabled:opacity-60 transition-colors">
                        <Check className="h-3.5 w-3.5" /> Accept
                      </button>
                      <button onClick={() => handleDecline(req)} disabled={acting}
                        className="flex-1 flex items-center justify-center gap-1.5 py-2 border border-red-300 text-red-500 text-xs font-semibold rounded-lg hover:bg-red-50 disabled:opacity-60 transition-colors">
                        <X className="h-3.5 w-3.5" /> Decline
                      </button>
                    </div>
                  </div>
                );
              })
            ) : filtered.length === 0 ? (
              <div className="text-center py-12 space-y-3">
                <div className="text-5xl">💬</div>
                <p className="text-gray-500 text-sm">No conversations yet</p>
                <button onClick={() => navigate('/explore')} className="text-[#5661f6] text-sm hover:underline">Explore activities</button>
              </div>
            ) : filtered.map(conv => {
              const name = getConvName(conv);
              const lastMsg = conv.messages?.[0]?.content || conv.lastMessage || '';
              const isActive = String(activeConv?.id) === String(conv.id);
              return (
                <div key={conv.id} onClick={() => openConversation(conv)}
                  className={`flex items-center gap-3 p-3 rounded-xl cursor-pointer transition-all mb-1 ${
                    isActive ? 'bg-[#5661f6]/10' : 'hover:bg-gray-50'
                  }`}>
                  <img src={getConvAvatar(conv)} alt={name} className="w-12 h-12 rounded-full object-cover flex-shrink-0" />
                  <div className="flex-1 min-w-0">
                    <div className="flex justify-between items-start gap-1">
                      <p className="font-semibold text-sm truncate">{name}</p>
                      {conv.messages?.[0]?.sentAt && <span className="text-xs text-gray-400 flex-shrink-0">{fmtTime(conv.messages[0].sentAt)}</span>}
                    </div>
                    <p className="text-xs text-gray-500 truncate mt-0.5">{lastMsg}</p>
                    <p className="text-xs text-[#5661f6] mt-0.5">{conv.activity?.title}</p>
                  </div>
                  {conv.unreadCount > 0 && (
                    <span className="bg-[#5661f6] text-white text-xs font-semibold px-2 py-0.5 rounded-full flex-shrink-0">{conv.unreadCount}</span>
                  )}
                </div>
              );
            })}
          </TabsContent>
        </Tabs>
      </div>

      {/* Chat window */}
      <div className={`${activeConv ? 'flex' : 'hidden md:flex'} flex-1 flex-col bg-white`}>
        {!activeConv ? (
          <div className="flex-1 flex items-center justify-center text-gray-400 flex-col gap-3">
            <MessageCircle className="h-12 w-12 text-gray-200" />
            <p>Select a conversation to start chatting</p>
          </div>
        ) : (
          <>
            <div className="border-b p-4 flex items-center gap-3">
              <button className="md:hidden p-1" onClick={() => setActiveConv(null)}>
                <ArrowLeft className="h-5 w-5" />
              </button>
              <img src={getConvAvatar(activeConv)} alt={getConvName(activeConv)} className="w-9 h-9 rounded-full" />
              <div className="flex-1">
                <p className="font-semibold text-sm">{getConvName(activeConv)}</p>
                <p className="text-xs text-gray-500">{activeConv.activity?.title}</p>
              </div>
            </div>

            <ScrollArea className="flex-1 p-4">
              <div className="space-y-3 max-w-2xl mx-auto">
                {messages.length === 0 && <p className="text-center text-gray-400 text-sm py-8">No messages yet. Say hello!</p>}
                {messages.map((msg: any, i: number) => {
                  const timeStr = fmtTime(new Date(msg.sentAt));
                  const nextMsg = messages[i + 1];
                  const isLastInTimeGroup = !nextMsg
                    || fmtTime(new Date(nextMsg.sentAt)) !== timeStr
                    || nextMsg.isCurrentUser !== msg.isCurrentUser;

                  if (msg.messageType === 'SYSTEM') {
                    const senderName = msg.sender?.name || msg.senderName || 'Someone';
                    return (
                      <div key={msg.id || msg.sentAt} className="flex items-center justify-center py-1">
                        <span className="text-xs text-gray-400 bg-gray-100 px-3 py-1 rounded-full">
                          {senderName} {msg.content}
                        </span>
                      </div>
                    );
                  }

                  return (
                    <div key={msg.id || msg.sentAt} className={`flex gap-2 ${msg.isCurrentUser ? 'flex-row-reverse' : 'flex-row'}`}>
                      {!msg.isCurrentUser && (
                        <div className="w-8 h-8 rounded-full bg-[#5661f6]/20 flex items-center justify-center text-xs font-semibold text-[#5661f6] flex-shrink-0">
                          {(msg.sender?.name || msg.senderName || '?')[0]}
                        </div>
                      )}
                      <div className={`flex flex-col max-w-[70%] ${msg.isCurrentUser ? 'items-end' : 'items-start'}`}>
                        {!msg.isCurrentUser && <span className="text-xs text-gray-500 mb-1 px-1">{msg.sender?.name || msg.senderName}</span>}
                        <div className={`rounded-2xl px-3.5 py-2 text-sm ${msg.isCurrentUser ? 'bg-[#5661f6] text-white' : 'bg-gray-100 text-gray-900'}`}>
                          {msg.content}
                        </div>
                        {isLastInTimeGroup && <span className="text-xs text-gray-400 mt-1 px-1">{timeStr}</span>}
                      </div>
                    </div>
                  );
                })}
                <div ref={messagesEndRef} />
              </div>
            </ScrollArea>

            <form onSubmit={handleSend} className="border-t p-4">
              <div className="flex gap-2 max-w-2xl mx-auto">
                <input value={messageText} onChange={e => setMessageText(e.target.value)}
                  placeholder="Type a message…"
                  className="flex-1 h-10 px-4 bg-gray-100 rounded-full text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20" />
                <button type="submit" disabled={!messageText.trim()}
                  className="w-10 h-10 bg-[#5661f6] text-white rounded-full flex items-center justify-center hover:bg-[#4551e6] transition-colors disabled:opacity-50">
                  <Send className="h-4 w-4" />
                </button>
              </div>
            </form>
          </>
        )}
      </div>
    </div>
  );
}
